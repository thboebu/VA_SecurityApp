Claude






Main1.ps1
# ####################################################################
#  SecureCheck - zusammengefügtes Script
#  Thomas, Julius, Tenzin
#
#  Zusammengefügt am 09.11.2026 aus drei Scripts:
#  (ergänzt am 10.11.2026: runder Trustscore-Kreis, siehe [Ä5])
#    - GUI-Script          (Startfenster + Hauptfenster, Windows Forms)
#    - Security_App        (Test-WindowsUpdate, Test-WindowsFirewall,
#                           Test-WindowsDefender)
#    - Trustscore-Script   (Berechnung des Trustscores)
#
#  ABLAUF BEIM START
#    1. STA-Prüfung                                   (Teil 0)
#    2. Die drei Prüffunktionen laufen, Details
#       erscheinen im PowerShell-Fenster              ([Ä3])
#    3. Der Trustscore wird berechnet                 (Teil 2)
#    4. Startfenster mit Ladebalken                   (Teil 3)
#    5. Hauptfenster mit den echten Ergebnissen       (Teil 3 + [Ä4])
#       und dem runden Trustscore-Kreis               ([Ä5])
#
#  AUFBAU DER DATEI
#    Teil 0   STA-Prüfung            aus dem Trustscore-Script, unverändert
#    Teil 1   Prüffunktionen         Security_App, unverändert
#    [Ä3]     Prüffunktionen aufrufen (neu)
#    Teil 2   Trustscore-Berechnung  aus dem Trustscore-Script, mit [Ä1] und [Ä2]
#    Teil 3   GUI                    GUI-Script, unverändert, [Ä4] und [Ä5] eingefügt
#
# --------------------------------------------------------------------
#  ÄNDERUNGEN  (jede Stelle ist im Code markiert, im Editor nach "[Ä" suchen)
#
#  [Ä1] Teil 2: Die Variable $Trustscore heisst jetzt $TrustscoreWert
#       (3 Zeilen).
#       Grund: PowerShell unterscheidet bei Variablen nicht zwischen
#       Gross- und Kleinschreibung. $Trustscore (Zahl aus dem Trustscore-
#       Script) und $trustScore (Label im Hauptfenster der GUI) wären
#       dieselbe Variable. Die GUI hätte den berechneten Score mit dem
#       Label überschrieben.
#
#  [Ä2] Teil 2: Das WPF-Fenster des Trustscore-Scripts ist entfernt
#       (Original-Zeile 7 "Add-Type ... PresentationFramework ..." und
#       Zeilen 56-140: XAML-Fenster mit Score-Kreis, Pfeil und Balken).
#       Gründe:
#       - Das Hauptfenster der GUI hat für Score und Status schon einen
#         Platz. Sonst würde der Score in zwei Fenstern angezeigt.
#       - Sobald in PowerShell ein WPF-Fenster geöffnet wird, schaltet
#         Windows die Skalierung für den ganzen Prozess um. Auf Laptops
#         mit 125 % oder 150 % Skalierung würde das Hauptfenster danach
#         kleiner dargestellt, die Schrift aber nicht. Texte würden
#         dann abgeschnitten.
#       Die Berechnung selbst (Punkte 15/15/10, 45 Tage, Rundung,
#       Schwellen 90/70, Farben) ist unverändert.
#
#  [Ä3] Neu: Die drei Prüffunktionen aus Teil 1 werden vor dem
#       Startfenster aufgerufen. Ihr Ergebnis (0 = in Ordnung,
#       1 = Problem) wird in drei Variablen gespeichert.
#
#  [Ä4] Neu: Die Ergebnisse werden ins Hauptfenster geschrieben:
#       Trustscore, Status, Name und Status der drei Funktionskarten,
#       Farbe der Karten und der Hinweistext unten.
#       Der GUI-Code selbst ist unverändert. [Ä4] überschreibt nur die
#       Platzhalter-Texte und Farben, bevor das Hauptfenster erscheint.
#
#  [Ä5] Neu (10.11.2026): Der runde Trustscore-Kreis aus dem
#       Trustscore-Script wird im Hauptfenster angezeigt, links im
#       Feld "Dein Sicherheitsstatus" (dort stand bisher nur die Zahl).
#       - Der Kreis wird mit Windows Forms gezeichnet, nicht mit WPF.
#         Das WPF-Fenster bleibt entfernt, Gründe siehe [Ä2].
#       - Aus dem Trustscore-Script übernommen: grauer Ring, farbiger
#         Bogen (Start oben, im Uhrzeigersinn, Länge = Score),
#         runde Enden, Strichdicke 10, Farben, Zahl und "von 100".
#       - Angepasst, damit es passt: Durchmesser 104 statt 150 (das Feld
#         ist 125 hoch), Zahl in Schriftgrösse 26 statt 34, das Wort
#         "Score" über der Zahl fehlt (kein Platz, rechts daneben steht
#         schon "Dein Sicherheitsstatus").
#       - Die zwei Labels $trustScore (Zahl) und $scoreBeschriftung
#         ("von 100") werden ausgeblendet, weil der Kreis beides selbst
#         zeichnet. Sie würden sonst einen Teil des Rings überdecken.
#       - Pfeil und Balken aus dem Trustscore-Script sind weiterhin
#         nicht übernommen.
#       Am GUI-Code, an [Ä1] bis [Ä4] und an der Berechnung ist nichts
#       geändert. [Ä5] ist ein einzelner, neu eingefügter Block direkt
#       vor "Hauptfenster anzeigen".
#
# --------------------------------------------------------------------
#  UNVERÄNDERT
#    - Teil 0, Teil 1 und Teil 3 sind Zeile für Zeile wie in euren
#      Originalen.
#    - Teil 2 ist bis auf [Ä1] und [Ä2] wie im Original.
#
#  OFFENE PUNKTE (bewusst NICHT geändert, bitte im Team entscheiden)
#    - Die Security_App (Karten) und das Trustscore-Script (Score)
#      prüfen nach unterschiedlichen Regeln, zum Beispiel:
#        Updates:   Security_App max. 35 Tage, Trustscore max. 45 Tage
#        Firewall:  Security_App prüft zusätzlich den Dienst mpssvc
#        Defender:  Security_App verlangt Windows Defender, der
#                   Trustscore akzeptiert auch einen anderen Virenschutz
#      Eine Karte kann deshalb "Problem gefunden" zeigen, obwohl der
#      Score dafür volle Punkte gibt (oder umgekehrt).
#    - Aus dem gleichen Grund laufen die Prüfungen zweimal
#      (einmal für die Karten, einmal für den Score).
#    - Die Buttons "Alle empfohlenen Funktionen aktivieren" und
#      "Erneut überprüfen" haben noch keine Funktion (wie im Original).
# ####################################################################


# ####################################################################
#  TEIL 0: STA-Prüfung
#  aus dem Trustscore-Script (Zeilen 1-5), unverändert.
#  Bleibt drin, obwohl das WPF-Fenster entfernt ist ([Ä2]):
#  Auch Windows Forms soll im STA-Modus laufen.
# ####################################################################

# WPF braucht STA
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
    return
}


# ####################################################################
#  TEIL 1: Prüffunktionen
#  Security_App, unverändert.
# ####################################################################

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


# ####################################################################
#  [Ä3] NEU: Prüffunktionen aus Teil 1 aufrufen
#  --------------------------------------------------------------------
#  Die Funktionen schreiben ihre Details mit Write-Host ins
#  PowerShell-Fenster und geben 0 (in Ordnung) oder 1 (Problem)
#  zurück. Diese Zahl wird hier gespeichert und in [Ä4] für die drei
#  Funktionskarten im Hauptfenster verwendet.
#  Test-WindowsUpdate läuft ohne -Search, weil die Online-Suche nach
#  neuen Updates lange dauern kann.
# ####################################################################

Write-Host "SecureCheck prüft dein Gerät ..."

$ergebnisDefender = Test-WindowsDefender
$ergebnisFirewall = Test-WindowsFirewall
$ergebnisUpdate   = Test-WindowsUpdate


# ####################################################################
#  TEIL 2: Trustscore-Berechnung
#  aus dem Trustscore-Script (Zeilen 9-53).
#  [Ä1] Variable $Trustscore umbenannt in $TrustscoreWert
#  [Ä2] Add-Type für WPF (Zeile 7) und WPF-Fenster (Zeilen 56-140) entfernt
# ####################################################################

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

# 2) Firewall aktiv (15) - alle Profile (Domain, Privat, Oeffentlich) muessen an sein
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

# Kaufmaennisch runden (62.5 -> 63), nicht .NET-Standard (62.5 -> 62)
# [Ä1] $Trustscore -> $TrustscoreWert (hier und in den zwei if-Zeilen unten)
$TrustscoreWert = [int][Math]::Round($Score / $MaxScore * 100, [MidpointRounding]::AwayFromZero)

if ($TrustscoreWert -ge 90)     { $Status = 'Gut';                $Color = '#7AC943' }   # [Ä1]
elseif ($TrustscoreWert -ge 70) { $Status = 'Noch nicht optimal'; $Color = '#F5A623' }   # [Ä1]
else                        { $Status = 'Kritisch';           $Color = '#E53935' }

# [Ä2] ENTFERNT: Hier stand im Trustscore-Script das WPF-Fenster
#      (Zeilen 56-140: XAML, Score-Kreis, Pfeil, Ladebalken, Statusfeld).
#      Score ($TrustscoreWert), Status ($Status) und Farbe ($Color)
#      werden stattdessen in [Ä4] im Hauptfenster der GUI angezeigt.
#      Gründe siehe Änderungsprotokoll oben.
#      Der Score-Kreis wird seit [Ä5] im Hauptfenster neu gezeichnet.


# ####################################################################
#  TEIL 3: GUI (Startfenster und Hauptfenster)
#  GUI-Script, unverändert. [Ä4] und [Ä5] sind vor "Hauptfenster anzeigen" eingefügt.
# ####################################################################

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
$funktion1Titel.Text = "Funktion 1"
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
$funktion2Titel.Text = "Funktion 2"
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
$funktion3Titel.Text = "Funktion 3"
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

# ####################################################################
#  [Ä4] NEU: Prüfergebnisse in das Hauptfenster eintragen
#  --------------------------------------------------------------------
#  Ersetzt die Platzhalter der GUI durch die echten Ergebnisse.
#  Der GUI-Code oben ist unverändert, hier werden nur Texte und
#  Farben gesetzt, bevor das Hauptfenster angezeigt wird.
# ####################################################################

# Trustscore und Status aus Teil 2.
# Die Farbe ($Color) kommt aus der Trustscore-Berechnung (grün / orange / rot).
$trustScore.Text      = "$TrustscoreWert"
$trustScore.ForeColor = [System.Drawing.ColorTranslator]::FromHtml($Color)
$statusText.Text      = $Status
$statusText.ForeColor = [System.Drawing.ColorTranslator]::FromHtml($Color)

# Funktionskarten mit den Ergebnissen aus [Ä3].
# Die Farben stammen aus der GUI:
#   grün   = in Ordnung  (wie Karte 1 und 2 im Original)
#   orange = Problem     (wie Karte 3 im Original)
function Set-FunktionsKarte {
    param($Karte, $TitelLabel, $StatusLabel, $Name, $Ergebnis)

    $TitelLabel.Text = $Name

    if ($Ergebnis -eq 0) {
        $StatusLabel.Text      = "Status: In Ordnung"
        $StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
        $Karte.BackColor       = [System.Drawing.Color]::FromArgb(232, 245, 237)
    }
    else {
        # 1 = Problem. Liefert eine Prüfung gar kein Ergebnis,
        # wird sicherheitshalber ebenfalls "Problem" angezeigt.
        $StatusLabel.Text      = "Status: Problem gefunden"
        $StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)
        $Karte.BackColor       = [System.Drawing.Color]::FromArgb(255, 243, 229)
    }
}

Set-FunktionsKarte -Karte $funktion1 -TitelLabel $funktion1Titel -StatusLabel $funktion1Status -Name "Windows Defender" -Ergebnis $ergebnisDefender
Set-FunktionsKarte -Karte $funktion2 -TitelLabel $funktion2Titel -StatusLabel $funktion2Status -Name "Windows-Firewall" -Ergebnis $ergebnisFirewall
Set-FunktionsKarte -Karte $funktion3 -TitelLabel $funktion3Titel -StatusLabel $funktion3Status -Name "Windows Update"   -Ergebnis $ergebnisUpdate

# Hinweis unten: Die Werte sind jetzt echte Prüfergebnisse,
# deshalb wird der Text "Beispielansicht - ..." ersetzt.
$hinweis.Text = "ⓘ Ergebnis der Prüfung beim Start. Details zu jeder Prüfung stehen im PowerShell-Fenster."

# ####################################################################
#  [Ä5] NEU: Runder Trustscore-Kreis im Hauptfenster
#  --------------------------------------------------------------------
#  Zeichnet den Score-Kreis aus dem Trustscore-Script (dort Zeilen
#  73-82 und 127-138) links in das Feld "Dein Sicherheitsstatus".
#  Gezeichnet wird mit Windows Forms im Paint-Ereignis von $statusPanel.
#  Verwendet werden $TrustscoreWert und $Color aus Teil 2.
#
#  Masse: Das Feld ist 125 hoch. Der Ring hat Durchmesser 104 und
#  Strichdicke 10, sein Mittelpunkt liegt bei x = 120, y = 61.
#  x = 120 ist die Mitte der bisherigen Score-Zahl.
# ####################################################################

# Die zwei Labels der GUI ausblenden. Zahl und "von 100" zeichnet der
# Kreis selbst, die Labels würden sonst einen Teil des Rings überdecken.
$trustScore.Visible        = $false
$scoreBeschriftung.Visible = $false

$statusPanel.Add_Paint({
    param($sender, $e)

    $g = $e.Graphics
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

    $scoreFarbe = [System.Drawing.ColorTranslator]::FromHtml($Color)

    # Grauer Ring im Hintergrund (wie im Trustscore-Script: #E5E7EB, Dicke 10)
    $stiftGrau = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#E5E7EB'), 10)
    $g.DrawEllipse($stiftGrau, 68, 9, 104, 104)

    # Farbiger Bogen passend zum Score: Start oben (-90 Grad), im Uhrzeigersinn
    if ($TrustscoreWert -gt 0) {
        $stiftScore = New-Object System.Drawing.Pen($scoreFarbe, 10)
        $stiftScore.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $stiftScore.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
        $winkel = [single](360 * [Math]::Min(100, $TrustscoreWert) / 100)
        $g.DrawArc($stiftScore, [single]68, [single]9, [single]104, [single]104, [single]-90, $winkel)
        $stiftScore.Dispose()
    }

    # Zahl und "von 100" in der Mitte des Kreises
    $mitte = New-Object System.Drawing.StringFormat
    $mitte.Alignment     = [System.Drawing.StringAlignment]::Center
    $mitte.LineAlignment = [System.Drawing.StringAlignment]::Center

    $schriftZahl  = New-Object System.Drawing.Font("Segoe UI", 26, [System.Drawing.FontStyle]::Bold)
    $schriftKlein = New-Object System.Drawing.Font("Segoe UI", 9)
    $pinselZahl   = New-Object System.Drawing.SolidBrush($scoreFarbe)
    $pinselKlein  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(50, 65, 56))

    $g.DrawString("$TrustscoreWert", $schriftZahl,  $pinselZahl,  (New-Object System.Drawing.PointF(120, 53)), $mitte)
    $g.DrawString("von 100",         $schriftKlein, $pinselKlein, (New-Object System.Drawing.PointF(120, 86)), $mitte)

    # Zeichenwerkzeuge wieder freigeben
    $stiftGrau.Dispose()
    $schriftZahl.Dispose()
    $schriftKlein.Dispose()
    $pinselZahl.Dispose()
    $pinselKlein.Dispose()
    $mitte.Dispose()
})

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

[void]$hauptForm.ShowDialog()
Claude hat die Antwort abgeschlossen
