#######################################################
#  App, um die Sicherheit des Laptops zu ermitteln    #
#    Thomas, Julius, Tenzin                           #
#######################################################


param(
    [switch]$ShowPopup   # optional: Ergebnis zusätzlich als Fenster anzeigen
)

function Get-WindowsDefenderStatus {
    #cmdletbinding ist da, um die Funktion zu erweitern.
    [CmdletBinding()]
    param()

    try {
        # Nur einmal abfragen statt mehrfach
        $mp      = Get-MpComputerStatus -ErrorAction Stop
        $service = Get-Service -Name WinDefend -ErrorAction Stop
    }
    catch {
        return [PSCustomObject]@{
            Healthy       = $false
            FailedChecks  = @("Defender-Status konnte nicht gelesen werden: $($_.Exception.Message)")
            AMRunningMode = $null
            Checks        = $null
        }
    }

    # Jede Prüfung liefert $true (ok) oder $false (Problem)
    $checks = [ordered]@{
        'Dienst WinDefend läuft'                   = ($service.Status -eq 'Running')
        'Antivirus aktiviert'                      = [bool]$mp.AntivirusEnabled
        'Echtzeitschutz aktiv'                     = [bool]$mp.RealTimeProtectionEnabled
        'Antispyware aktiviert'                    = [bool]$mp.AntispywareEnabled
        'Läuft im Normalmodus (kein Drittanbieter)' = ($mp.AMRunningMode -eq 'Normal')
        'Manipulationsschutz aktiv'                = [bool]$mp.IsTamperProtected
        'Signaturen höchstens 3 Tage alt'          = ($mp.AntivirusSignatureAge -le 3)
    }

    $failed = @($checks.GetEnumerator() | Where-Object { -not $_.Value } | ForEach-Object { $_.Key })

    [PSCustomObject]@{
        Healthy       = ($failed.Count -eq 0)
        FailedChecks  = $failed
        AMRunningMode = $mp.AMRunningMode
        Checks        = $checks
    }
}

$result = Get-WindowsDefenderStatus

if ($result.Healthy) {
    $message = "Windows Defender funktioniert: alle Prüfungen bestanden."
    Write-Host $message -ForegroundColor Green
}
else {
    $message = "Mindestens eine Überprüfung des Windows Defender ist fehlgeschlagen:`n - " +
               ($result.FailedChecks -join "`n - ")
    Write-Host $message -ForegroundColor Red
}

if ($ShowPopup) {
    Add-Type -AssemblyName System.Windows.Forms
    $icon = if ($result.Healthy) { 'Information' } else { 'Warning' }
    [System.Windows.Forms.MessageBox]::Show($message, 'Windows Defender Status', 'OK', $icon) | Out-Null
}

# Exit-Code für Automatisierung: 0 = ok, 1 = Problem
exit ([int](-not $result.Healthy))
