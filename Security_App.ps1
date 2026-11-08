#######################################################
#  App, um die Sicherheit des Laptops zu ermitteln    #
#    Thomas, Julius, Tenzin                           #
#######################################################



function Test-WindowsUpdate {

    param(
        [switch]$Search   # zusätzlich bei den Windows-Servern nach neuen Updates suchen, wenn aktiviert.
    )

    $problem = $false

    # 1. Ist der Windows-Update-Dienst vorhanden und nicht deaktiviert?
    # --> wuauserv = windows update autoupdate service!
    $dienst = Get-Service -Name wuauserv -ErrorAction SilentlyContinue

    #Wenn der Dienst nicht vorhanden ist oder -equals 'Disabled', Output an User
    if (-not $dienst -or $dienst.StartType -eq 'Disabled') {
        Write-Host "Windows-Update-Dienst fehlt oder ist DEAKTIVIERT" -ForegroundColor Red
        $problem = $true
    }

    # 2. Wann wurde das letzte Update installiert? (Warnung bei mehr als 35 Tagen)
    $letztes = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1

    if ($letztes) {
        $tage = (New-TimeSpan -Start $letztes.InstalledOn -End (Get-Date)).Days
        Write-Host "Letztes Update: $($letztes.HotFixID) vor $tage Tagen"

        if ($tage -gt 35) {
            Write-Host "Das letzte Update ist älter als 35 Tage" -ForegroundColor Yellow
            $problem = $true
        }
    }
    else {
        Write-Host "Es konnte nicht ein installiertes Update gefunden werden" -ForegroundColor Yellow
    }

    # 3. Wartet ein Neustart?
    $neustart = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'

    if ($neustart) {
        Write-Host "Ein Neustart wegen Update muss gemacht werden" -ForegroundColor Yellow
        $problem = $true
    }

    # 4. Nur mit -Search: online nach neuen Updates suchen (dauert etwas)
    if ($Search) {
        Write-Host "Update-Suche ..."
        try {
            $suche   = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
            $updates = $suche.Search("IsInstalled=0 and IsHidden=0").Updates

            if ($updates.Count -eq 0) {
                Write-Host "Keine neuen Updates gefunden: das System ist aktuell" -ForegroundColor Green
            }
            else {
                Write-Host "$($updates.Count) Update(s) verfügbar:" -ForegroundColor Yellow
                foreach ($u in $updates) { Write-Host " - $($u.Title)" }
                $problem = $true
            }
        }
        catch {
            Write-Host "Updatesuche fehlgeschlagen: $($_.Exception.Message)" -ForegroundColor Red
            $problem = $true
        }
    }
    else {
        Write-Host "Tipp: mit -Search wird online nach neuen Updates gesucht."
    }

    # Ergebnis
    if ($problem) {
        Write-Host "Mindestens eine Prüfung ist nicht in Ordnung" -ForegroundColor Red
    }
    else {
        Write-Host "Windows Update: alles in Ordnung" -ForegroundColor Green
    }

    return [int]$problem
}



function Test-WindowsFirewall {

    # wird der boolean-Wert 0 / 1 gespeichert, ob ein Problem mit der Firewall vorliegt.
    $dienst   = Get-Service -Name mpssvc
    $profile  = Get-NetFirewallProfile
    $problem  = $false

    # 1. Läuft Firewall? (wenn Parameter “Status” nicht equals ‘Running’) dann: Output und Variable $Problem wird gefüllt.
    if ($dienst.Status -ne 'Running') {
        Write-Host "Dienst Windows-Firewall läuft NICHT" -ForegroundColor Red
        $problem = $true
    }

    # 2. Ist jedes FW-Profil (Domain, Private, Public) turned on?
    # Schlussendlich wird durch jedes $profile gegangen, und überprüft ($p ist ein Beispiel) – (-ne steht für not equal)
    foreach ($p in $profile) {
        if ($p.Enabled -ne 'True') {
            Write-Host "Profil $($p.Name) ist AUSGESCHALTET" -ForegroundColor Red
            $problem = $true
        }
    }

    # Result = Ergebnis. Wenn Variable $Problem befüllt ist, dann wird Fehlermeldung ausgegeben.
    if ($problem) {
        Write-Host "Mindestens eine Prüfung ist fehlgeschlagen" -ForegroundColor Red
    }
    else {
        Write-Host "Windows-Firewall ist in Ordnung" -ForegroundColor Green
    }

    return [int]$problem
}
    

    
function Test-WindowsDefender {

    param(
        [switch]$ShowPopup   # Ergebnis kann als Fenster (Windows Forms) angezeigt werden.
    )

    function Get-WindowsDefenderStatus {
        #cmdletbinding ist da, um die Funktion zu erweitern.
        [CmdletBinding()]
        param()

        try {
            # Nur einmal abfragen nach den Services
            $mp      = Get-MpComputerStatus -ErrorAction Stop
            $service = Get-Service -Name WinDefend -ErrorAction Stop
        }
        catch {
            # Wenn Fehler, wird ein custom Object zurückgegeben (PSCustomObject)
            return [PSCustomObject]@{
                Healthy       = $false
                FailedChecks  = @("Defender-Status konnte nicht gelesen werden: $($_.Exception.Message)")
                AMRunningMode = $null
                Checks        = $null
            }
        }

        # Jede Prüfung gibt $true (ok) oder $false (Problem) aus
        $checks = [ordered]@{
            'Dienst WinDefend läuft' = ($service.Status -eq 'Running')
            'Antivirus aktiviert'    = [bool]$mp.AntivirusEnabled
            'Echtzeitschutz aktiv'   = [bool]$mp.RealTimeProtectionEnabled
            'Antispyware aktiviert' = [bool]$mp.AntispywareEnabled
        }

        # mithilfe des Enumerators wird durch die Checks durchgegangen
        $failed = @($checks.GetEnumerator() | Where-Object { -not $_.Value } | ForEach-Object { $_.Key })

        [PSCustomObject]@{
            Healthy       = ($failed.Count -eq 0)
            FailedChecks  = $failed
            AMRunningMode = $mp.AMRunningMode
            Checks        = $checks
        }
    }

    # Im hier vereinfachten Output wird kein AMRunningMode mitgegeben,
    # da dies weiter oben im Code definiert wird.

    $result = Get-WindowsDefenderStatus

    # Wenn das Resultat (die Checks) 'Healthy' sind
    if ($result.Healthy) {
        $message = "Windows Defender funktioniert: alle Prüfungen bestanden."
        Write-Host $message -ForegroundColor Green
    }
    # Sonst wird eine Fehlermeldung ausgegeben.
    else {
        $message = "Mindestens eine Überprüfung des Windows Defender ist fehlgeschlagen:`n - " +
                   ($result.FailedChecks -join "`n - ")
        Write-Host $message -ForegroundColor Red
    }

    # Exit-Code für Automatisierung: 0 = alles paletti, 1 = Problem
    return [int](-not $result.Healthy)
}
