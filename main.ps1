# ====================================================================
# main.ps1 - SecureCheck
# --------------------------------------------------------------------
# [ÄNDERUNG] Hinweis zu den Markierungen in dieser Datei:
# Alles, was beim Verknüpfen von GUI, Trustscore und Prüffunktionen
# eingefügt oder verändert wurde, ist mit [ÄNDERUNG] markiert.
# Mit Strg+F nach "[ÄNDERUNG" suchen, um alle Stellen zu finden.
#
#   NEU          = neu eingefügter Code
#   GEÄNDERT     = bestehende Zeile angepasst (der alte Wert steht dabei)
#   VERSCHOBEN   = Code unverändert, steht nur an einer anderen Stelle
#   DEAKTIVIERT  = Code auskommentiert, aber nicht gelöscht
#
# Alles ohne Markierung ist der unveränderte Originalcode.
# ====================================================================

# [ÄNDERUNG - VERSCHOBEN] Diese STA-Prüfung stand bisher am Anfang von
# Teil 3. Sie startet das Skript bei Bedarf neu und muss deshalb ganz
# oben stehen, sonst würden die Fenster doppelt erscheinen.
# Der Code selbst ist unverändert. (STA gilt auch für Windows Forms.)
# WPF braucht STA
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
    return
}



# ====================================================================
# main.ps1 - TEIL 1: Prueffunktionen (Windows Update, Firewall, Defender)
# ====================================================================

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



# ====================================================================
# main.ps1 - TEIL 2: Grafische Benutzeroberflaeche (Startfenster + Hauptfenster)
# ====================================================================

# ============================================
# SecureCheck - Grafische Benutzeroberfläche
# Schritt 1: Grundfenster
# ============================================

# Windows Forms und Zeichenfunktionen laden
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Windows-Forms-Verhalten initialisieren
[System.Windows.Forms.Application]::EnableVisualStyles()

# --------------------------------------------
# Hauptfenster erstellen
# --------------------------------------------

$form = New-Object System.Windows.Forms.Form

$form.Text = "SecureCheck - Dein Windows-Sicherheitshelfer"
$form.ClientSize = New-Object System.Drawing.Size(1000, 700)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.ControlBox = $false

$form.BackColor = [System.Drawing.Color]::FromArgb(245, 249, 246)
$form.MinimumSize = New-Object System.Drawing.Size(800, 600)

# Schrift für die Oberfläche
$form.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)

# --------------------------------------------
# Logo: Schild mit Häkchen als Textsymbol
# --------------------------------------------

$logo = New-Object System.Windows.Forms.Label
$logo.Text = "🛡"
$logo.Location = New-Object System.Drawing.Point(30, 30)
$logo.Size = New-Object System.Drawing.Size(75, 75)
$logo.Font = New-Object System.Drawing.Font(
    "Segoe UI Symbol", 36, [System.Drawing.FontStyle]::Regular
)
$logo.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$logo.AutoSize = $false

$form.Controls.Add($logo)

# --------------------------------------------
# App-Name
# --------------------------------------------

$titel = New-Object System.Windows.Forms.Label
$titel.Text = "SecureCheck"
$titel.Location = New-Object System.Drawing.Point(125, 25)
$titel.Size = New-Object System.Drawing.Size(700, 55)
$titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 26, [System.Drawing.FontStyle]::Bold
)
$titel.AutoSize = $false
$titel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$titel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

$form.Controls.Add($titel)

# --------------------------------------------
# Untertitel
# --------------------------------------------

$untertitel = New-Object System.Windows.Forms.Label
$untertitel.Text = "Dein Windows-Sicherheitshelfer"
$untertitel.Location = New-Object System.Drawing.Point(130, 80)
$untertitel.Size = New-Object System.Drawing.Size(700, 35)
$untertitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15, [System.Drawing.FontStyle]::Regular
)
$untertitel.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

$form.Controls.Add($untertitel)

# --------------------------------------------
# Trennlinie
# --------------------------------------------

$linie = New-Object System.Windows.Forms.Panel
$linie.Location = New-Object System.Drawing.Point(30, 130)
$linie.Size = New-Object System.Drawing.Size(920, 2)
$linie.BackColor = [System.Drawing.Color]::FromArgb(200, 220, 207)

$form.Controls.Add($linie)

# --------------------------------------------
# Willkommenstext
# --------------------------------------------

$willkommen = New-Object System.Windows.Forms.Label
$willkommen.Text = "Willkommen bei SecureCheck!"
$willkommen.Location = New-Object System.Drawing.Point(50, 190)
$willkommen.Size = New-Object System.Drawing.Size(880, 60)
$willkommen.Font = New-Object System.Drawing.Font(
    "Segoe UI", 25, [System.Drawing.FontStyle]::Bold
)
$willkommen.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)
$willkommen.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$form.Controls.Add($willkommen)

# --------------------------------------------
# Erklärung
# --------------------------------------------

# Erklärung
$beschreibung = New-Object System.Windows.Forms.Label
$beschreibung.Text = "Überprüfe die Sicherheit deines Windows-Geräts.`r`nSecureCheck hilft dir, wichtige Sicherheitsfunktionen zu kontrollieren."
$beschreibung.Location = New-Object System.Drawing.Point(60, 290)
$beschreibung.Size = New-Object System.Drawing.Size(860, 110)
$beschreibung.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15, [System.Drawing.FontStyle]::Regular
)
$beschreibung.ForeColor = [System.Drawing.Color]::FromArgb(50, 65, 56)
$beschreibung.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$beschreibung.AutoSize = $false

$form.Controls.Add($beschreibung)

# --------------------------------------------
# Ladebalken am unteren Rand
# --------------------------------------------

$ladeText = New-Object System.Windows.Forms.Label
$ladeText.Text = "SecureCheck wird gestartet..."
$ladeText.Location = New-Object System.Drawing.Point(200, 555)
$ladeText.Size = New-Object System.Drawing.Size(600, 30)
$ladeText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)
$ladeText.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)
$ladeText.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$form.Controls.Add($ladeText)

$ladebalken = New-Object System.Windows.Forms.ProgressBar
$ladebalken.Location = New-Object System.Drawing.Point(200, 590)
$ladebalken.Size = New-Object System.Drawing.Size(600, 22)
$ladebalken.Minimum = 0
$ladebalken.Maximum = 100
$ladebalken.Value = 0
$ladebalken.Style = "Continuous"

$form.Controls.Add($ladebalken)

# --------------------------------------------
# Prozentanzeige
# --------------------------------------------

$prozentText = New-Object System.Windows.Forms.Label
$prozentText.Text = "0 %"
$prozentText.Location = New-Object System.Drawing.Point(200, 615)
$prozentText.Size = New-Object System.Drawing.Size(600, 30)
$prozentText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$prozentText.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)
$prozentText.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$form.Controls.Add($prozentText)

# --------------------------------------------
# Ladeanimation
# --------------------------------------------

$ladeTimer = New-Object System.Windows.Forms.Timer
$ladeTimer.Interval = 40

# Timer für die kurze Pause bei 100 %
$abschlussTimer = New-Object System.Windows.Forms.Timer
$abschlussTimer.Interval = 500

$ladeTimer.Add_Tick({
    if ($ladebalken.Value -lt 100) {
        $neuerWert = [Math]::Min(100, $ladebalken.Value + 2)

        $ladebalken.Value = $neuerWert
        $prozentText.Text = "$neuerWert %"
    }

    if ($ladebalken.Value -ge 100) {
        $ladeTimer.Stop()
        $ladeText.Text = "Bereit!"
        $abschlussTimer.Start()
    }
})

$abschlussTimer.Add_Tick({
    $abschlussTimer.Stop()
    $form.Close()
})

# Timer erst starten, wenn das Fenster sichtbar ist
$form.Add_Shown({
    $ladeTimer.Start()
})

# Timer aufräumen, wenn das Fenster geschlossen wird
$form.Add_FormClosed({
    $ladeTimer.Stop()
    $abschlussTimer.Stop()
    $ladeTimer.Dispose()
    $abschlussTimer.Dispose()
})

# --------------------------------------------
# Fenster anzeigen
# --------------------------------------------

[void]$form.ShowDialog()

# --------------------------------------------
# Zweites Fenster: SecureCheck-Hauptapp
# --------------------------------------------

$hauptForm = New-Object System.Windows.Forms.Form
$hauptForm.Text = "SecureCheck - Sicherheitsübersicht"
$hauptForm.ClientSize = New-Object System.Drawing.Size(1000, 700)
$hauptForm.StartPosition = "CenterScreen"
$hauptForm.FormBorderStyle = "FixedSingle"
$hauptForm.MaximizeBox = $false

$hauptForm.BackColor = [System.Drawing.Color]::FromArgb(245, 249, 246)
$hauptForm.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)

# --------------------------------------------
# Logo
# --------------------------------------------

$hauptLogo = New-Object System.Windows.Forms.Label
$hauptLogo.Text = "🛡"
$hauptLogo.Location = New-Object System.Drawing.Point(30, 15)
$hauptLogo.Size = New-Object System.Drawing.Size(55, 55)
$hauptLogo.Font = New-Object System.Drawing.Font(
    "Segoe UI Symbol", 30
)
$hauptLogo.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$hauptForm.Controls.Add($hauptLogo)

# --------------------------------------------
# Titel
# --------------------------------------------

$hauptTitel = New-Object System.Windows.Forms.Label
$hauptTitel.Text = "SecureCheck"
$hauptTitel.Location = New-Object System.Drawing.Point(90, 15)
$hauptTitel.Size = New-Object System.Drawing.Size(700, 50)
$hauptTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 20, [System.Drawing.FontStyle]::Bold
)
$hauptTitel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

$hauptForm.Controls.Add($hauptTitel)

# --------------------------------------------
# Untertitel
# --------------------------------------------

$hauptUntertitel = New-Object System.Windows.Forms.Label
$hauptUntertitel.Text = "Dein Windows-Sicherheitshelfer"
$hauptUntertitel.Location = New-Object System.Drawing.Point(95, 60)
$hauptUntertitel.Size = New-Object System.Drawing.Size(700, 35)
$hauptUntertitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15
)
$hauptUntertitel.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

$hauptForm.Controls.Add($hauptUntertitel)

# --------------------------------------------
# Trennlinie
# --------------------------------------------

$hauptLinie = New-Object System.Windows.Forms.Panel
$hauptLinie.Location = New-Object System.Drawing.Point(30, 105)
$hauptLinie.Size = New-Object System.Drawing.Size(920, 2)
$hauptLinie.BackColor = [System.Drawing.Color]::FromArgb(200, 220, 207)

$hauptForm.Controls.Add($hauptLinie)

# --------------------------------------------
# Sicherheitsstatus / Trust Score
# --------------------------------------------

$statusPanel = New-Object System.Windows.Forms.Panel
$statusPanel.Location = New-Object System.Drawing.Point(30, 125)
$statusPanel.Size = New-Object System.Drawing.Size(920, 125)
$statusPanel.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)
$statusPanel.BorderStyle = "FixedSingle"

$hauptForm.Controls.Add($statusPanel)

# Trust Score Platzhalter
$trustScore = New-Object System.Windows.Forms.Label
$trustScore.Text = "--"
$trustScore.Location = New-Object System.Drawing.Point(30, 5)
$trustScore.Size = New-Object System.Drawing.Size(180, 70)
$trustScore.Font = New-Object System.Drawing.Font(
    "Segoe UI", 36, [System.Drawing.FontStyle]::Bold
)
$trustScore.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
$trustScore.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$statusPanel.Controls.Add($trustScore)

# Score Beschriftung
$scoreBeschriftung = New-Object System.Windows.Forms.Label
$scoreBeschriftung.Text = "von 100"
$scoreBeschriftung.Location = New-Object System.Drawing.Point(30, 80)
$scoreBeschriftung.Size = New-Object System.Drawing.Size(180, 25)
$scoreBeschriftung.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12
)
$scoreBeschriftung.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$statusPanel.Controls.Add($scoreBeschriftung)

# Status Titel
$statusTitel = New-Object System.Windows.Forms.Label
$statusTitel.Text = "Dein Sicherheitsstatus"
$statusTitel.Location = New-Object System.Drawing.Point(230, 15)
$statusTitel.Size = New-Object System.Drawing.Size(650, 45)
$statusTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 20, [System.Drawing.FontStyle]::Bold
)
$statusTitel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

$statusPanel.Controls.Add($statusTitel)

# Status Text Platzhalter
$statusText = New-Object System.Windows.Forms.Label
$statusText.Text = "Hier erscheint später dein Sicherheitsstatus."
$statusText.Location = New-Object System.Drawing.Point(230, 65)
$statusText.Size = New-Object System.Drawing.Size(650, 40)
$statusText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 14
)
$statusText.ForeColor = [System.Drawing.Color]::FromArgb(50, 65, 56)

$statusPanel.Controls.Add($statusText)

# --------------------------------------------
# Sicherheitsfunktion 1 - Platzhalter
# --------------------------------------------

$funktion1 = New-Object System.Windows.Forms.Panel
$funktion1.Location = New-Object System.Drawing.Point(30, 270)
$funktion1.Size = New-Object System.Drawing.Size(450, 100)
$funktion1.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)
$funktion1.BorderStyle = "FixedSingle"

$hauptForm.Controls.Add($funktion1)

# Icon Platzhalter
$icon1 = New-Object System.Windows.Forms.Label
$icon1.Text = "🛡"
$icon1.Location = New-Object System.Drawing.Point(15, 20)
$icon1.Size = New-Object System.Drawing.Size(65, 60)
$icon1.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)
$icon1.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$funktion1.Controls.Add($icon1)

# Funktionsname Platzhalter
$funktion1Titel = New-Object System.Windows.Forms.Label
# [ÄNDERUNG - GEÄNDERT] vorher: "Funktion 1" (Platzhalter)
$funktion1Titel.Text = "Windows Defender"
$funktion1Titel.Location = New-Object System.Drawing.Point(90, 15)
$funktion1Titel.Size = New-Object System.Drawing.Size(330, 30)
$funktion1Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion1.Controls.Add($funktion1Titel)

# Status Platzhalter
$funktion1Status = New-Object System.Windows.Forms.Label
$funktion1Status.Text = "Status: Platzhalter"
$funktion1Status.Location = New-Object System.Drawing.Point(90, 50)
$funktion1Status.Size = New-Object System.Drawing.Size(330, 30)
$funktion1Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion1.Controls.Add($funktion1Status)

# --------------------------------------------
# Sicherheitsfunktion 2 - Platzhalter
# --------------------------------------------

$funktion2 = New-Object System.Windows.Forms.Panel
$funktion2.Location = New-Object System.Drawing.Point(500, 270)
$funktion2.Size = New-Object System.Drawing.Size(450, 100)
$funktion2.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)
$funktion2.BorderStyle = "FixedSingle"

$hauptForm.Controls.Add($funktion2)

# Icon Platzhalter
$icon2 = New-Object System.Windows.Forms.Label
$icon2.Text = "🛡"
$icon2.Location = New-Object System.Drawing.Point(15, 20)
$icon2.Size = New-Object System.Drawing.Size(65, 60)
$icon2.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)
$icon2.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$funktion2.Controls.Add($icon2)

# Funktionsname Platzhalter
$funktion2Titel = New-Object System.Windows.Forms.Label
# [ÄNDERUNG - GEÄNDERT] vorher: "Funktion 2" (Platzhalter)
$funktion2Titel.Text = "Windows-Firewall"
$funktion2Titel.Location = New-Object System.Drawing.Point(90, 15)
$funktion2Titel.Size = New-Object System.Drawing.Size(330, 30)
$funktion2Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion2.Controls.Add($funktion2Titel)

# Status Platzhalter
$funktion2Status = New-Object System.Windows.Forms.Label
$funktion2Status.Text = "Status: Platzhalter"
$funktion2Status.Location = New-Object System.Drawing.Point(90, 50)
$funktion2Status.Size = New-Object System.Drawing.Size(330, 30)
$funktion2Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion2.Controls.Add($funktion2Status)

# --------------------------------------------
# Sicherheitsfunktion 3 - Platzhalter
# --------------------------------------------

$funktion3 = New-Object System.Windows.Forms.Panel
$funktion3.Location = New-Object System.Drawing.Point(275, 385)
$funktion3.Size = New-Object System.Drawing.Size(450, 100)
$funktion3.BackColor = [System.Drawing.Color]::FromArgb(255, 243, 229)
$funktion3.BorderStyle = "FixedSingle"

$hauptForm.Controls.Add($funktion3)

# Icon Platzhalter
$icon3 = New-Object System.Windows.Forms.Label
$icon3.Text = "🛡"
$icon3.Location = New-Object System.Drawing.Point(15, 20)
$icon3.Size = New-Object System.Drawing.Size(65, 60)
$icon3.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)
$icon3.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$funktion3.Controls.Add($icon3)

# Funktionsname Platzhalter
$funktion3Titel = New-Object System.Windows.Forms.Label
# [ÄNDERUNG - GEÄNDERT] vorher: "Funktion 3" (Platzhalter)
$funktion3Titel.Text = "Windows Update"
$funktion3Titel.Location = New-Object System.Drawing.Point(90, 15)
$funktion3Titel.Size = New-Object System.Drawing.Size(330, 30)
$funktion3Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion3.Controls.Add($funktion3Titel)

# Status Platzhalter
$funktion3Status = New-Object System.Windows.Forms.Label
$funktion3Status.Text = "Status: Platzhalter"
$funktion3Status.Location = New-Object System.Drawing.Point(90, 50)
$funktion3Status.Size = New-Object System.Drawing.Size(330, 30)
$funktion3Status.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

$funktion3.Controls.Add($funktion3Status)

# --------------------------------------------
# Alle empfohlenen Funktionen aktivieren
# --------------------------------------------

$alleAktivieren = New-Object System.Windows.Forms.Button
$alleAktivieren.Text = "Alle empfohlenen Funktionen aktivieren"
$alleAktivieren.Location = New-Object System.Drawing.Point(30, 505)
$alleAktivieren.Size = New-Object System.Drawing.Size(920, 55)
$alleAktivieren.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16, [System.Drawing.FontStyle]::Bold
)
$alleAktivieren.BackColor = [System.Drawing.Color]::FromArgb(23, 140, 90)
$alleAktivieren.ForeColor = [System.Drawing.Color]::White
$alleAktivieren.FlatStyle = "Flat"

$hauptForm.Controls.Add($alleAktivieren)

# --------------------------------------------
# Erneut überprüfen
# --------------------------------------------

$erneutPruefen = New-Object System.Windows.Forms.Button
$erneutPruefen.Text = "Erneut überprüfen"
$erneutPruefen.Location = New-Object System.Drawing.Point(30, 570)
$erneutPruefen.Size = New-Object System.Drawing.Size(920, 55)
$erneutPruefen.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16, [System.Drawing.FontStyle]::Bold
)
$erneutPruefen.BackColor = [System.Drawing.Color]::White
$erneutPruefen.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
$erneutPruefen.FlatStyle = "Flat"

$hauptForm.Controls.Add($erneutPruefen)

# --------------------------------------------
# Hinweis unten
# --------------------------------------------

$hinweis = New-Object System.Windows.Forms.Label
$hinweis.Text = "ⓘ Beispielansicht – die angezeigten Sicherheitswerte sind noch keine echten Prüfergebnisse."
$hinweis.Location = New-Object System.Drawing.Point(35, 640)
$hinweis.Size = New-Object System.Drawing.Size(920, 30)
$hinweis.Font = New-Object System.Drawing.Font(
    "Segoe UI", 10
)
$hinweis.ForeColor = [System.Drawing.Color]::FromArgb(100, 120, 130)

$hauptForm.Controls.Add($hinweis)

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

# [ÄNDERUNG - VERSCHOBEN] Die Zeile "[void]$hauptForm.ShowDialog()" stand bisher hier.
# Sie steht jetzt ganz am Ende der Datei (Teil 4), weil vorher noch die
# Funktionen aus Teil 3 und Teil 4 definiert werden müssen.



# ====================================================================
# main.ps1 - TEIL 3: Trustscore berechnen
# ====================================================================

# [ÄNDERUNG - VERSCHOBEN] Die STA-Prüfung ("WPF braucht STA") stand bisher hier.
# Sie steht jetzt unverändert ganz oben in der Datei.

# [ÄNDERUNG - DEAKTIVIERT] WPF wird nicht mehr geladen, weil der Trustscore
# jetzt im Windows-Forms-Hauptfenster (Teil 2) angezeigt wird.
# Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# [ÄNDERUNG - NEU] Die Berechnung ist jetzt in die Funktion Get-Trustscore
# verpackt. So kann das Hauptfenster sie aufrufen, auch mehrmals über den
# Button "Erneut überprüfen". Die Zeilen der Berechnung sind unverändert,
# sie sind nur eingerückt.
function Get-Trustscore {

    # Trustscore berechnen
    # Rohpunkte: Virenschutz 15 + Firewall 15 + Updates 10 = 40
    # Anzeige:   auf 100 umgerechnet (15 = 37.5 %, 10 = 25 %)
    # Ein Check, der nicht ausgefuehrt werden kann, zaehlt als 0 Punkte
    # (er faellt NICHT aus der Wertung).

    $Score    = 0
    $MaxScore = 0

    # 1) Virenschutz aktiv (15)
    $MaxScore += 15
    $avOk = $false
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.AntivirusEnabled -and $mp.RealTimeProtectionEnabled) { $avOk = $true }
    } catch { }
    if (-not $avOk) {
        # Drittanbieter-Virenschutz erkennen (nur Windows-Client, auf Server gibt es SecurityCenter2 nicht)
        try {
            $av = Get-CimInstance -Namespace 'root/SecurityCenter2' -ClassName AntiVirusProduct -ErrorAction Stop
            if ($av | Where-Object { $_.productState -band 0x1000 }) { $avOk = $true }   # 0x1000 = Echtzeitschutz an
        } catch { }
    }
    if ($avOk) { $Score += 15 }

    # 2) Firewall aktiv (15) - alle Profile (Domain, Privat, Öffentlich) muessen an sein
    $MaxScore += 15
    try {
        $fw = Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop
        if ($fw -and -not ($fw | Where-Object { "$($_.Enabled)" -ne 'True' })) { $Score += 15 }
    } catch { }

    # 3) Windows-Updates (10) - letztes Update hoechstens 45 Tage alt
    $MaxScore += 10
    try {
        $last = Get-HotFix -ErrorAction Stop | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1
        if ($last -and ((Get-Date) - $last.InstalledOn).Days -le 45) { $Score += 10 }
    } catch { }

    # Kaufmännisch runden (62.5 -> 63), nicht .NET-Standard (62.5 -> 62)
    $Trustscore = [int][Math]::Round($Score / $MaxScore * 100, [MidpointRounding]::AwayFromZero)

    if ($Trustscore -ge 90)     { $Status = 'Gut';                $Color = '#7AC943' }
    elseif ($Trustscore -ge 70) { $Status = 'Noch nicht optimal'; $Color = '#F5A623' }
    else                        { $Status = 'Kritisch';           $Color = '#E53935' }

    # [ÄNDERUNG - NEU] Ergebnis an das Hauptfenster zurückgeben:
    # Score (0-100), Status-Text und Farbe.
    [PSCustomObject]@{
        Trustscore = $Trustscore
        Status     = $Status
        Color      = $Color
    }
}


# [ÄNDERUNG - DEAKTIVIERT] Das eigene WPF-Fenster für den Trustscore ist
# auskommentiert (zwischen <# und #>). Der Score erscheint jetzt im
# Hauptfenster; sonst würde sich nach dem Schliessen noch ein zweites
# Fenster öffnen. Der Code ist unverändert und kann wieder aktiviert werden.
<#
# Anzeige wie auf dem Bild
[xml]$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStartupLocation="CenterScreen" Background="White" FontFamily="Segoe UI">
  <DockPanel>
  
    <!-- Hauptbereich -->
    <Border Margin="20" BorderBrush="#707070" BorderThickness="1" Padding="24">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <!-- Score-Kreis -->
        <Grid Width="150" Height="150">
          <Ellipse Stroke="#E5E7EB" StrokeThickness="10"/>
          <Path x:Name="ScoreArc" StrokeThickness="10" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
            <TextBlock Text="Score" HorizontalAlignment="Center"/>
            <TextBlock x:Name="TxtScore" FontSize="34" FontWeight="Bold" HorizontalAlignment="Center"/>
            <TextBlock Text="von 100" HorizontalAlignment="Center"/>
          </StackPanel>
        </Grid>

        <!-- Pfeil -->
        <Path Grid.Column="1" Stroke="Black" StrokeThickness="1.5" Fill="Black" VerticalAlignment="Center" Margin="8,0"
              Data="M0,5 L18,5 M18,0 L26,5 L18,10 Z"/>

        <!-- Ladebalken -->
        <StackPanel Grid.Column="2" Width="160" VerticalAlignment="Center">
          <ProgressBar x:Name="Bar" Height="16" Minimum="0" Maximum="100"/>
          <TextBlock x:Name="TxtBar" HorizontalAlignment="Center" Margin="0,4,0,0" Foreground="#6B7280"/>
        </StackPanel>

        <!-- Sicherheitsstatus -->
        <StackPanel Grid.Column="3" Margin="50,0,0,0" VerticalAlignment="Center" HorizontalAlignment="Left">
          <Border BorderBrush="#707070" BorderThickness="1" Padding="30,6">
            <TextBlock Text="Dein Sicherheitsstatus" FontSize="24"/>
          </Border>
          <Border BorderBrush="#707070" BorderThickness="1" Padding="14,6" HorizontalAlignment="Left">
            <TextBlock x:Name="TxtStatus" FontSize="20" FontWeight="SemiBold"/>
          </Border>
        </StackPanel>
      </Grid>
    </Border>
  </DockPanel>
</Window>
'@

$Window    = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $Xaml))
$ScoreArc  = $Window.FindName('ScoreArc')
$TxtScore  = $Window.FindName('TxtScore')
$Bar       = $Window.FindName('Bar')
$TxtBar    = $Window.FindName('TxtBar')
$TxtStatus = $Window.FindName('TxtStatus')

$Brush = (New-Object Windows.Media.BrushConverter).ConvertFromString($Color)

# Werte setzen
$TxtScore.Text        = $Trustscore
$Bar.Value            = $Trustscore
$Bar.Foreground       = $Brush
$TxtBar.Text          = "$Trustscore %"
$TxtStatus.Text       = $Status
$TxtStatus.Foreground = $Brush
$ScoreArc.Stroke      = $Brush

# Kreisbogen passend zum Score zeichnen (Start oben, im Uhrzeigersinn)
$r = 70; $c = 75
$p = [Math]::Min(99.99, $Trustscore) / 100
if ($p -gt 0) {
    $angle = 2 * [Math]::PI * $p
    $x = $c + $r * [Math]::Sin($angle)
    $y = $c - $r * [Math]::Cos($angle)
    if ($p -gt 0.5) { $large = 1 } else { $large = 0 }
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $ScoreArc.Data = [Windows.Media.Geometry]::Parse(
        [string]::Format($inv, 'M {0},{1} A {2},{2} 0 {3} 1 {4},{5}', $c, ($c - $r), $r, $large, $x, $y))
}

[void]$Window.ShowDialog()
#>



# ====================================================================
# main.ps1 - TEIL 4: Verknüpfung von GUI, Trustscore und Prüffunktionen
# [ÄNDERUNG - NEU] Dieser ganze Teil ist neu. Er verbindet:
#   - die Prüffunktionen aus Teil 1  -> mit den drei Kacheln im Hauptfenster
#   - den Trustscore aus Teil 3      -> mit dem Statusbereich im Hauptfenster
# ====================================================================

# [ÄNDERUNG - NEU] Farben für die Kacheln. Es sind die gleichen Farbwerte,
# die in Teil 2 schon verwendet werden (grün = in Ordnung, orange = Problem).
$farbeOkHintergrund      = [System.Drawing.Color]::FromArgb(232, 245, 237)
$farbeOkText             = [System.Drawing.Color]::FromArgb(23, 115, 75)
$farbeProblemHintergrund = [System.Drawing.Color]::FromArgb(255, 243, 229)
$farbeProblemText        = [System.Drawing.Color]::FromArgb(200, 80, 20)

# [ÄNDERUNG - NEU] Tooltip: zeigt die Detailmeldungen einer Prüfung an,
# wenn man den Mauszeiger auf eine Kachel hält (bleibt 20 Sekunden sichtbar).
$kachelTip = New-Object System.Windows.Forms.ToolTip
$kachelTip.AutoPopDelay = 20000

# [ÄNDERUNG - NEU] Führt EINE Prüffunktion aus Teil 1 aus und zeigt das
# Ergebnis in einer Kachel an. Die Prüffunktionen selbst bleiben unverändert.
function Show-Pruefergebnis {

    param(
        [string]$Funktion,   # Name der Prüffunktion aus Teil 1, z.B. 'Test-WindowsFirewall'
        $Kachel,             # Panel der Kachel (z.B. $funktion1)
        $StatusLabel         # Status-Label in der Kachel (z.B. $funktion1Status)
    )

    # Solange nichts anderes bewiesen ist, gilt die Prüfung als Problem.
    $problem   = $true
    $meldungen = @()

    try {
        # Die Prüffunktionen schreiben ihre Meldungen mit Write-Host und geben
        # am Schluss 0 (in Ordnung) oder 1 (Problem) zurück.
        # "6>&1" leitet die Write-Host-Meldungen in die Variable um, damit sie
        # im Fenster angezeigt werden können.
        $ausgabe = & $Funktion 6>&1

        # Meldungen (Write-Host) herausfiltern. Der Konsolen-Tipp zu -Search
        # wird weggelassen, weil er im Fenster nichts nützt.
        $meldungen = @($ausgabe |
            Where-Object { $_ -is [System.Management.Automation.InformationRecord] } |
            ForEach-Object { "$_" } |
            Where-Object { $_ -notlike 'Tipp:*' })

        # Rückgabewert (0 oder 1) herausfiltern. Fehlt er, gilt es als Problem.
        $code    = @($ausgabe | Where-Object { $_ -is [int] }) | Select-Object -Last 1
        $problem = ($code -ne 0)
    }
    catch {
        $meldungen = @("Die Prüfung konnte nicht ausgeführt werden: $($_.Exception.Message)")
    }

    # Kachel einfärben und Status-Text setzen
    if ($problem) {
        $StatusLabel.Text      = "Status: Problem gefunden"
        $StatusLabel.ForeColor = $farbeProblemText
        $Kachel.BackColor      = $farbeProblemHintergrund
    }
    else {
        $StatusLabel.Text      = "Status: In Ordnung"
        $StatusLabel.ForeColor = $farbeOkText
        $Kachel.BackColor      = $farbeOkHintergrund
    }

    # Detailmeldungen als Tooltip an die Kachel und an alles darin hängen
    $tipText = $meldungen -join "`r`n"
    foreach ($element in @($Kachel) + @($Kachel.Controls)) {
        $kachelTip.SetToolTip($element, $tipText)
    }

    # Kachel sofort neu zeichnen
    $Kachel.Refresh()
}

# [ÄNDERUNG - NEU] Führt alle Prüfungen aus und aktualisiert das ganze
# Hauptfenster. Wird beim Öffnen des Fensters und beim Klick auf
# "Erneut überprüfen" aufgerufen.
function Update-Sicherheitsanzeige {

    # Während der Prüfung: Sanduhr anzeigen, Button sperren, Texte auf "wird geprüft" setzen
    $hauptForm.Cursor      = [System.Windows.Forms.Cursors]::WaitCursor
    $erneutPruefen.Enabled = $false

    $trustScore.Text      = "..."
    $statusText.Text      = "Dein Gerät wird überprüft ..."
    $funktion1Status.Text = "Status: wird geprüft ..."
    $funktion2Status.Text = "Status: wird geprüft ..."
    $funktion3Status.Text = "Status: wird geprüft ..."
    $hinweis.Text         = "ⓘ Überprüfung läuft ..."

    # Fenster sofort neu zeichnen, damit die Texte sichtbar sind, bevor die Prüfungen laufen
    $hauptForm.Refresh()

    try {
        # Kachel 1-3: Prüffunktionen aus Teil 1
        Show-Pruefergebnis -Funktion 'Test-WindowsDefender' -Kachel $funktion1 -StatusLabel $funktion1Status
        Show-Pruefergebnis -Funktion 'Test-WindowsFirewall' -Kachel $funktion2 -StatusLabel $funktion2Status
        Show-Pruefergebnis -Funktion 'Test-WindowsUpdate'   -Kachel $funktion3 -StatusLabel $funktion3Status

        # Trustscore aus Teil 3 berechnen und oben im Statusbereich anzeigen
        $ergebnis = Get-Trustscore

        $trustScore.Text      = "$($ergebnis.Trustscore)"
        $trustScore.ForeColor = [System.Drawing.ColorTranslator]::FromHtml($ergebnis.Color)
        $statusText.Text      = $ergebnis.Status

        # Der Hinweis "Beispielansicht" stimmt jetzt nicht mehr: es sind echte Ergebnisse.
        $hinweis.Text = "ⓘ Letzte Überprüfung: $(Get-Date -Format 'dd.MM.yyyy HH:mm:ss') – für Details den Mauszeiger auf eine Kachel halten."
    }
    finally {
        # Egal ob erfolgreich oder nicht: Button und Mauszeiger wieder freigeben
        $erneutPruefen.Enabled = $true
        $hauptForm.Cursor      = [System.Windows.Forms.Cursors]::Default
    }
}

# [ÄNDERUNG - NEU] Beim Öffnen des Hauptfensters automatisch überprüfen
$hauptForm.Add_Shown({
    Update-Sicherheitsanzeige
})

# [ÄNDERUNG - NEU] Button "Erneut überprüfen" führt die Überprüfung noch einmal aus
$erneutPruefen.Add_Click({
    Update-Sicherheitsanzeige
})

# [ÄNDERUNG - NEU] Tooltip aufräumen, wenn das Hauptfenster geschlossen wird
$hauptForm.Add_FormClosed({
    $kachelTip.Dispose()
})

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

# [ÄNDERUNG - VERSCHOBEN] Diese Zeile stand bisher am Ende von Teil 2.
# Sie muss ganz am Schluss stehen, weil das Fenster erst geöffnet werden
# darf, wenn alle Funktionen (Teil 3 und Teil 4) definiert sind.
[void]$hauptForm.ShowDialog()
