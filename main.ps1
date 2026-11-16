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
# --------------------------------------------------------------------
# [ÄNDERUNG 2] Zweite Ausbaustufe: "Einstellungen öffnen"
# Alles, was für den Sprung in die Windows-Einstellungen eingefügt oder
# verändert wurde, ist mit [ÄNDERUNG 2] markiert (gleiche Zusätze wie oben:
# NEU / GEÄNDERT / VERSCHOBEN / DEAKTIVIERT).
# Mit Strg+F nach "[ÄNDERUNG 2" suchen, um nur diese Stellen zu finden.
#
# Was dazugekommen ist:
#   - Jede Kachel hat einen Button "Einstellungen öffnen". Er erscheint nur,
#     wenn die Prüfung dieser Kachel ein Problem gefunden hat.
#   - Die Funktion Open-Einstellungen (Teil 4) öffnet die passende Seite:
#       Defender -> Windows-Sicherheit, Viren- & Bedrohungsschutz
#       Firewall -> Windows-Sicherheit, Firewall- & Netzwerkschutz
#       Update   -> Einstellungen, Windows Update
#   - Der Button "Alle empfohlenen Funktionen aktivieren" öffnet nach einer
#     Rückfrage die Einstellungen aller Bereiche mit Problem.
# --------------------------------------------------------------------
# [ÄNDERUNG 3] Dritte Ausbaustufe: Schrift passt sich der Kachel an
# Markierung: [ÄNDERUNG 3] (Strg+F).
#
# Problem: Windows zeichnet die Schrift je nach Anzeigeskalierung grösser
# (100 %, 125 %, 150 % - siehe Einstellungen > System > Anzeige). Die Breite
# der Kacheln ist aber in Pixeln fix. Bei 150 % wurden die Texte deshalb
# abgeschnitten ("Windows Defe" statt "Windows Defender").
#
# Lösung: Die neue Funktion Set-PassendeSchrift (Teil 4) misst vor dem
# Anzeigen, wie breit der Text wirklich wird, und wählt die grösste
# Schriftgrösse, bei der er noch in das Kästchen passt. Dadurch sieht die
# App auf jedem Laptop richtig aus - auch auf denen von Thomas und Tenzin,
# wenn dort eine andere Skalierung eingestellt ist.
# --------------------------------------------------------------------
# [ÄNDERUNG 4] Vierte Ausbaustufe: Trustscore.ps1 vollständig übernommen
# Markierung: [ÄNDERUNG 4] (Strg+F).
#
# Ausgangslage: Die Berechnung aus Trustscore.ps1 war schon in Teil 3
# (Funktion Get-Trustscore). Was in der Oberfläche noch fehlte, war die
# ANZEIGE aus Trustscore.ps1: der Score-Ring, also der farbige Kreisbogen
# um die Zahl, der zeigt, wie viel von 100 Punkten erreicht ist.
#
# Warum nicht einfach Trustscore.ps1 mitstarten?
# Trustscore.ps1 zeichnet den Ring mit WPF und öffnet dafür ein EIGENES
# Fenster. SecureCheck ist aber mit Windows Forms gebaut. Zwei Fenster
# nacheinander wären für den Benutzer verwirrend, darum ist der Ring jetzt
# direkt im Statusbereich des Hauptfensters nachgebaut - mit denselben
# Werten wie im Original:
#
#   Trustscore.ps1 (WPF)              SecureCheck (Windows Forms, Teil 2)
#   ------------------------------    ----------------------------------
#   Ellipse, Stroke #E5E7EB           grauer Ring (DrawEllipse)
#   Path "ScoreArc", oben/rechtsum    farbiger Bogen (DrawArc, -90 Grad)
#   StrokeThickness 10                Stiftbreite 9 (Kreis ist kleiner)
#   TextBlock "Score"                 Label $scoreTitel
#   TextBlock "TxtScore"              Label $trustScore (war schon da)
#   TextBlock "von 100"               Label $scoreBeschriftung (war schon da)
#   TextBlock "TxtStatus" + Farbe     Label $statusText + Farbe
#
# Damit es mit der Oberfläche übereinstimmt, wurde ausserdem angepasst:
#   - Die Statusfarben: Trustscore.ps1 verwendet ein helles Grün (#7AC943)
#     und ein Gelborange (#F5A623). Diese Farben passen nicht zum übrigen
#     SecureCheck (dunkelgrün #17734B, orange #C85014). Get-Trustscore gibt
#     jetzt die Farben der App zurück, die alten Werte stehen als Kommentar
#     daneben und können jederzeit zurückgesetzt werden.
#   - Der Statusbereich färbt sich wie die Kacheln (grün / orange / rot),
#     je nach Ergebnis.
#   - Das auskommentierte WPF-Fenster weiter unten ist auf den Stand des
#     neuen Trustscore.ps1 gebracht (ohne Pfeil und Ladebalken).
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

# [ÄNDERUNG 4 - NEU] Score-Ring aus Trustscore.ps1.
#
# Diese zwei Variablen sind der Zustand des Rings. Das Zeichnen passiert
# später im Paint-Ereignis (siehe unten), und das läuft NICHT einmalig,
# sondern immer dann, wenn Windows die Fläche neu zeichnen muss (Fenster
# verschieben, in den Vordergrund holen, Invalidate aufrufen). Darum
# dürfen die Werte nicht im Paint stehen: sie werden hier abgelegt und
# in Teil 4 (Update-Sicherheitsanzeige) auf das Prüfergebnis gesetzt.
#
# "$script:" heisst: die Variable gehört der ganzen Datei und nicht nur
# der Funktion, die sie setzt. Ohne das würde Update-Sicherheitsanzeige
# eine eigene, lokale Kopie anlegen und der Ring bliebe auf 0 stehen.
$script:kreisScore = 0
$script:kreisFarbe = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Zeichenfläche für den Ring. Keine BackColor gesetzt: dadurch übernimmt
# das Panel automatisch die Farbe von $statusPanel - auch dann, wenn diese
# später je nach Ergebnis auf orange oder rot wechselt.
$scoreKreis = New-Object System.Windows.Forms.Panel
$scoreKreis.Location = New-Object System.Drawing.Point(26, 4)
$scoreKreis.Size = New-Object System.Drawing.Size(116, 116)

$statusPanel.Controls.Add($scoreKreis)

# [ÄNDERUNG 4 - NEU] Der Ring selbst. In Trustscore.ps1 übernimmt WPF das
# Zeichnen (Ellipse + Path); Windows Forms hat dafür kein fertiges
# Steuerelement, darum wird hier mit GDI+ gezeichnet:
#   DrawEllipse = voller Kreis (grauer Hintergrund)
#   DrawArc     = Teilkreis    (farbiger Score)
$scoreKreis.Add_Paint({

    param($absender, $e)

    # Kanten glätten, sonst wird der Kreis stufig
    $e.Graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

    # Quadrat, in das der Kreis gezeichnet wird. 6 Pixel Abstand zum Rand,
    # damit die 9 Pixel dicke Linie (4.5 pro Seite) nicht abgeschnitten wird.
    $kreisFeld = New-Object System.Drawing.Rectangle(6, 6, 104, 104)

    # 1) Grauer Ring als Hintergrund = die 100 möglichen Punkte
    #    (in Trustscore.ps1: <Ellipse Stroke="#E5E7EB" StrokeThickness="10"/>)
    $stiftGrau = New-Object System.Drawing.Pen(
        [System.Drawing.Color]::FromArgb(229, 231, 235), [single]9)
    $e.Graphics.DrawEllipse($stiftGrau, $kreisFeld)
    $stiftGrau.Dispose()

    # 2) Farbiger Bogen = die erreichten Punkte
    #    (in Trustscore.ps1: <Path x:Name="ScoreArc" .../>)
    if ($script:kreisScore -gt 0) {

        # 100 Punkte = 360 Grad, also z.B. 75 Punkte = 270 Grad
        $winkel = 360 * ([Math]::Min(100, $script:kreisScore) / 100)

        $stiftScore = New-Object System.Drawing.Pen($script:kreisFarbe, [single]9)

        # Runde Enden wie im Original (StrokeStartLineCap / StrokeEndLineCap)
        $stiftScore.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $stiftScore.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round

        # -90 Grad = oben beginnen, positiver Winkel = im Uhrzeigersinn
        $e.Graphics.DrawArc($stiftScore, $kreisFeld, -90, $winkel)

        $stiftScore.Dispose()
    }
})

# [ÄNDERUNG 4 - NEU] Beschriftung "Score" über der Zahl, wie in
# Trustscore.ps1 (<TextBlock Text="Score"/>).
# BackColor Transparent: so bleibt der farbige Bogen dahinter sichtbar.
$scoreTitel = New-Object System.Windows.Forms.Label
$scoreTitel.Text = "Score"
$scoreTitel.Location = New-Object System.Drawing.Point(24, 24)
$scoreTitel.Size = New-Object System.Drawing.Size(68, 15)
$scoreTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 8, [System.Drawing.FontStyle]::Regular
)
$scoreTitel.BackColor = [System.Drawing.Color]::Transparent
$scoreTitel.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)
$scoreTitel.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$scoreKreis.Controls.Add($scoreTitel)

# Trust Score Platzhalter
$trustScore = New-Object System.Windows.Forms.Label
$trustScore.Text = "--"
# [ÄNDERUNG 4 - GEÄNDERT] vorher: Location(30, 5) / Size(180, 70) direkt auf
# $statusPanel und Schrift 36. Die Zahl steht jetzt MITTEN IM Score-Ring,
# darum sind Position und Grösse auf den Kreis abgestimmt (Mittelpunkt des
# Kreises ist 58 / 58). Die Schriftgrösse 21 entspricht umgerechnet der
# FontSize 34 aus Trustscore.ps1: der Kreis dort ist 150 Pixel gross,
# hier 116 - die Zahl wird also im gleichen Verhältnis kleiner.
# Set-PassendeSchrift (Teil 4) verkleinert sie zusätzlich, falls Windows
# mit 125 % oder 150 % Skalierung arbeitet.
$trustScore.Location = New-Object System.Drawing.Point(24, 39)
$trustScore.Size = New-Object System.Drawing.Size(68, 38)
$trustScore.Font = New-Object System.Drawing.Font(
    "Segoe UI", 21, [System.Drawing.FontStyle]::Bold
)
$trustScore.BackColor = [System.Drawing.Color]::Transparent
$trustScore.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
$trustScore.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# [ÄNDERUNG 4 - GEÄNDERT] vorher: $statusPanel.Controls.Add($trustScore)
$scoreKreis.Controls.Add($trustScore)

# Score Beschriftung
$scoreBeschriftung = New-Object System.Windows.Forms.Label
$scoreBeschriftung.Text = "von 100"
# [ÄNDERUNG 4 - GEÄNDERT] vorher: Location(30, 80) / Size(180, 25) auf
# $statusPanel und Schrift 12. Steht jetzt unter der Zahl im Kreis.
$scoreBeschriftung.Location = New-Object System.Drawing.Point(24, 77)
$scoreBeschriftung.Size = New-Object System.Drawing.Size(68, 15)
$scoreBeschriftung.Font = New-Object System.Drawing.Font(
    "Segoe UI", 8
)
$scoreBeschriftung.BackColor = [System.Drawing.Color]::Transparent
$scoreBeschriftung.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)
$scoreBeschriftung.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# [ÄNDERUNG 4 - GEÄNDERT] vorher: $statusPanel.Controls.Add($scoreBeschriftung)
$scoreKreis.Controls.Add($scoreBeschriftung)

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
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 15) / Size(195, 30).
# Der Titel steht jetzt weiter oben und darf die ganze Kachelbreite nutzen:
# Der Button sitzt tiefer, darum stört er hier nicht mehr.
$funktion1Titel.Location = New-Object System.Drawing.Point(90, 8)
$funktion1Titel.Size = New-Object System.Drawing.Size(300, 30)
# Die Grösse 13 ist nur der Startwert. Set-PassendeSchrift (Teil 4)
# verkleinert sie, falls der Text sonst nicht in die Kachel passt.
$funktion1Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)
$funktion1Titel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

$funktion1.Controls.Add($funktion1Titel)

# Status Platzhalter
$funktion1Status = New-Object System.Windows.Forms.Label
$funktion1Status.Text = "Platzhalter"
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 45) / Size(190, 45) und
# der Text begann mit "Status: ". Das Wort ist weggefallen, weil der Titel
# direkt darüber schon sagt, worum es geht - so bleibt der Text kurz genug
# und die Schrift muss nicht winzig werden.
$funktion1Status.Location = New-Object System.Drawing.Point(90, 42)
$funktion1Status.Size = New-Object System.Drawing.Size(195, 48)
# [ÄNDERUNG 3 - NEU] Eigene Schrift statt der 12 aus dem Fenster, damit
# Set-PassendeSchrift einen festen Startwert hat.
$funktion1Status.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion1Status.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$funktion1Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion1.Controls.Add($funktion1Status)

# [ÄNDERUNG 2 - NEU] Button, der die Windows-Einstellungen zum Defender öffnet.
# Visible = $false: Der Button ist am Anfang unsichtbar und wird erst
# eingeblendet, wenn die Prüfung ein Problem gefunden hat (Teil 4,
# Funktion Show-Pruefergebnis). Der Klick wird ebenfalls in Teil 4 verknüpft.
$funktion1Button = New-Object System.Windows.Forms.Button
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Text "Einstellungen öffnen",
# Location(285, 47), Size(150, 40), Schrift 9.5.
$funktion1Button.Text = "Einstellungen"
$funktion1Button.Location = New-Object System.Drawing.Point(295, 40)
$funktion1Button.Size = New-Object System.Drawing.Size(143, 45)
$funktion1Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 10, [System.Drawing.FontStyle]::Bold
)
$funktion1Button.BackColor = [System.Drawing.Color]::White
$funktion1Button.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)
$funktion1Button.FlatStyle = "Flat"
$funktion1Button.Visible = $false

$funktion1.Controls.Add($funktion1Button)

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
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 15) / Size(195, 30)
$funktion2Titel.Location = New-Object System.Drawing.Point(90, 8)
$funktion2Titel.Size = New-Object System.Drawing.Size(300, 30)
$funktion2Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)
$funktion2Titel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

$funktion2.Controls.Add($funktion2Titel)

# Status Platzhalter
$funktion2Status = New-Object System.Windows.Forms.Label
$funktion2Status.Text = "Platzhalter"
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 45) / Size(190, 45),
# Text mit "Status: " davor, Schrift 12 aus dem Fenster
$funktion2Status.Location = New-Object System.Drawing.Point(90, 42)
$funktion2Status.Size = New-Object System.Drawing.Size(195, 48)
$funktion2Status.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion2Status.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$funktion2Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion2.Controls.Add($funktion2Status)

# [ÄNDERUNG 2 - NEU] Button, der die Einstellungen der Firewall öffnet
$funktion2Button = New-Object System.Windows.Forms.Button
# [ÄNDERUNG 3 - GEÄNDERT] kürzerer Text, tiefer platziert, grösserer Startwert
$funktion2Button.Text = "Einstellungen"
$funktion2Button.Location = New-Object System.Drawing.Point(295, 40)
$funktion2Button.Size = New-Object System.Drawing.Size(143, 45)
$funktion2Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 10, [System.Drawing.FontStyle]::Bold
)
$funktion2Button.BackColor = [System.Drawing.Color]::White
$funktion2Button.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)
$funktion2Button.FlatStyle = "Flat"
$funktion2Button.Visible = $false

$funktion2.Controls.Add($funktion2Button)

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
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 15) / Size(195, 30)
$funktion3Titel.Location = New-Object System.Drawing.Point(90, 8)
$funktion3Titel.Size = New-Object System.Drawing.Size(300, 30)
$funktion3Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)
$funktion3Titel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

$funktion3.Controls.Add($funktion3Titel)

# Status Platzhalter
$funktion3Status = New-Object System.Windows.Forms.Label
$funktion3Status.Text = "Platzhalter"
# [ÄNDERUNG 3 - GEÄNDERT] vorher: Location(90, 45) / Size(190, 45),
# Text mit "Status: " davor, Schrift 12 aus dem Fenster
$funktion3Status.Location = New-Object System.Drawing.Point(90, 42)
$funktion3Status.Size = New-Object System.Drawing.Size(195, 48)
$funktion3Status.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion3Status.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$funktion3Status.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

$funktion3.Controls.Add($funktion3Status)

# [ÄNDERUNG 2 - NEU] Button, der die Einstellungen von Windows Update öffnet
$funktion3Button = New-Object System.Windows.Forms.Button
# [ÄNDERUNG 3 - GEÄNDERT] kürzerer Text, tiefer platziert, grösserer Startwert
$funktion3Button.Text = "Einstellungen"
$funktion3Button.Location = New-Object System.Drawing.Point(295, 40)
$funktion3Button.Size = New-Object System.Drawing.Size(143, 45)
$funktion3Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 10, [System.Drawing.FontStyle]::Bold
)
$funktion3Button.BackColor = [System.Drawing.Color]::White
$funktion3Button.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)
$funktion3Button.FlatStyle = "Flat"
$funktion3Button.Visible = $false

$funktion3.Controls.Add($funktion3Button)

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
# [ÄNDERUNG 3 - NEU] Falls der Text doch einmal zu lang ist, endet er mit
# "..." statt mitten im Wort abgeschnitten zu werden.
$hinweis.AutoEllipsis = $true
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

    # [ÄNDERUNG 4 - GEÄNDERT] Die Farben sind jetzt die Farben der
    # SecureCheck-Oberfläche, damit Score-Ring, Statustext und Kacheln
    # zusammenpassen. Die Grenzwerte (90 / 70) und die Statustexte sind
    # unverändert aus Trustscore.ps1.
    #
    #   vorher (Trustscore.ps1)      jetzt (Farben aus Teil 2)
    #   ---------------------------  --------------------------------------
    #   Gut                #7AC943   #17734B  (23, 115, 75)   = Kachel grün
    #   Noch nicht optimal #F5A623   #C85014  (200, 80, 20)   = Kachel orange
    #   Kritisch           #E53935   #C62828  (198, 40, 40)   = dunkleres Rot
    #
    # [ÄNDERUNG 4 - NEU] "Hintergrund" kommt dazu: die helle Füllfarbe für
    # den Statusbereich, passend zur Schriftfarbe - genau wie bei den
    # Kacheln (hellgrün / hellorange / hellrot).
    if ($Trustscore -ge 90)     { $Status = 'Gut';                $Color = '#17734B'; $Hintergrund = '#E8F5ED' }
    elseif ($Trustscore -ge 70) { $Status = 'Noch nicht optimal'; $Color = '#C85014'; $Hintergrund = '#FFF3E5' }
    else                        { $Status = 'Kritisch';           $Color = '#C62828'; $Hintergrund = '#FDECEA' }

    # [ÄNDERUNG - NEU] Ergebnis an das Hauptfenster zurückgeben:
    # Score (0-100), Status-Text und Farbe.
    # [ÄNDERUNG 4 - GEÄNDERT] zusätzlich die Hintergrundfarbe.
    [PSCustomObject]@{
        Trustscore  = $Trustscore
        Status      = $Status
        Color       = $Color
        Hintergrund = $Hintergrund
    }
}


# [ÄNDERUNG - DEAKTIVIERT] Das eigene WPF-Fenster für den Trustscore ist
# auskommentiert (zwischen <# und #>). Der Score erscheint jetzt im
# Hauptfenster; sonst würde sich nach dem Schliessen noch ein zweites
# Fenster öffnen. Der Code ist unverändert und kann wieder aktiviert werden.
#
# [ÄNDERUNG 4 - GEÄNDERT] Dieser Block ist auf den Stand des aktuellen
# Trustscore.ps1 gebracht: der Pfeil und der Ladebalken daneben sind
# weggefallen, es bleiben Score-Kreis und Sicherheitsstatus. Genau diese
# Anzeige ist in Teil 2 mit Windows Forms nachgebaut.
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

        <!-- Sicherheitsstatus -->
        <StackPanel Grid.Column="1" Margin="50,0,0,0" VerticalAlignment="Center" HorizontalAlignment="Left">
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
$TxtStatus = $Window.FindName('TxtStatus')

$Brush = (New-Object Windows.Media.BrushConverter).ConvertFromString($Color)

# Werte setzen
$TxtScore.Text        = $Trustscore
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

# [ÄNDERUNG 4 - NEU] Farben für den Statusbereich, solange die Prüfung läuft
# (neutral, wie beim Start des Fensters).
$farbeNeutralHintergrund = [System.Drawing.Color]::FromArgb(232, 245, 237)
$farbeNeutralText        = [System.Drawing.Color]::FromArgb(50, 65, 56)

# [ÄNDERUNG 3 - NEU] Sucht die grösste Schriftgrösse, bei der der Text noch
# in ein Steuerelement (Label oder Button) passt.
#
# Warum es das braucht: Die Kacheln sind in Pixeln fix (450 x 100). Wie breit
# ein Text in Pixeln wird, hängt aber von der Anzeigeskalierung von Windows ab
# (100 %, 125 %, 150 %). Bei 150 % braucht derselbe Text anderthalb mal so
# viel Platz - darum wurde "Windows Defender" vorher zu "Windows Defe".
#
# TextRenderer.MeasureText misst den Text so, wie Windows ihn wirklich
# zeichnet. Die Schleife probiert von gross nach klein und nimmt die erste
# Grösse, die hineinpasst.
#
# Referenztext: der längste Text, der an dieser Stelle später vorkommen kann.
# So haben alle drei Kacheln die gleiche Schriftgrösse, auch wenn in der einen
# "In Ordnung" und in der anderen "Problem gefunden" steht.
function Set-PassendeSchrift {

    param(
        $Steuerelement,             # Label oder Button
        [string]$Referenztext,      # längster möglicher Text (leer = aktueller Text)
        [single]$MaxGroesse = 12,   # damit wird begonnen
        [single]$MinGroesse = 7,    # kleiner wird es nicht
        [int]$Rand = 10             # Reserve in Pixel (Rahmen, Innenabstand)
    )

    if (-not $Referenztext) {
        $Referenztext = $Steuerelement.Text
    }

    # Schriftart und Stil (fett / normal) bleiben, nur die Grösse ändert sich
    $familie = $Steuerelement.Font.FontFamily
    $stil    = $Steuerelement.Font.Style
    $platz   = $Steuerelement.Width - $Rand

    for ($groesse = $MaxGroesse; $groesse -gt $MinGroesse; $groesse -= 0.5) {

        $testschrift = New-Object System.Drawing.Font($familie, $groesse, $stil)
        $breite      = [System.Windows.Forms.TextRenderer]::MeasureText($Referenztext, $testschrift).Width

        if ($breite -le $platz) {
            $Steuerelement.Font = $testschrift
            return $groesse
        }

        # Diese Grösse war zu breit: Testschrift wieder freigeben
        $testschrift.Dispose()
    }

    # Selbst die kleinste Grösse passt nicht: trotzdem die kleinste nehmen
    $Steuerelement.Font = New-Object System.Drawing.Font($familie, $MinGroesse, $stil)
    return $MinGroesse
}

# [ÄNDERUNG - NEU] Tooltip: zeigt die Detailmeldungen einer Prüfung an,
# wenn man den Mauszeiger auf eine Kachel hält (bleibt 20 Sekunden sichtbar).
$kachelTip = New-Object System.Windows.Forms.ToolTip
$kachelTip.AutoPopDelay = 20000

# [ÄNDERUNG 2 - NEU] Merkt sich nach jeder Überprüfung, welcher Bereich ein
# Problem hat. Der Button "Alle empfohlenen Funktionen aktivieren" liest das
# aus, damit nur die Einstellungen geöffnet werden, die wirklich nötig sind.
$problemGefunden = @{
    Defender = $false
    Firewall = $false
    Update   = $false
}

# [ÄNDERUNG 2 - NEU] Reihenfolge und Klartext-Namen der drei Bereiche.
# Die Namen erscheinen in den Meldungsfenstern, damit der Benutzer weiss,
# welche Seite geöffnet wird.
$bereichsReihenfolge = @('Defender', 'Firewall', 'Update')

$bereichsNamen = @{
    Defender = 'Windows-Sicherheit > Viren- & Bedrohungsschutz'
    Firewall = 'Windows-Sicherheit > Firewall- & Netzwerkschutz'
    Update   = 'Einstellungen > Windows Update'
}

# [ÄNDERUNG 2 - NEU] Öffnet die Windows-Einstellungen zum passenden Bereich.
#
# Windows kennt dafür zwei Adress-Arten (wie "https://" im Browser):
#   windowsdefender://...  -> Seite in der App "Windows-Sicherheit"
#   ms-settings:...        -> Seite in den Windows-Einstellungen
# Es ist pro Bereich mehr als eine Adresse hinterlegt: Nicht jede Seite gibt
# es in jeder Windows-Version. Die Schleife nimmt die erste, die funktioniert
# (Fallback). Als letzte Reserve kommt bei der Firewall die alte
# Systemsteuerung (control.exe firewall.cpl).
#
# Wichtig: Es wird nur die Seite geöffnet, nichts automatisch umgestellt.
# Das Ein- und Ausschalten macht der Benutzer selbst in Windows - so bleibt
# die Kontrolle bei ihm und es braucht keine Administrator-Rechte.
function Open-Einstellungen {

    param(
        [ValidateSet('Defender', 'Firewall', 'Update')]
        [string]$Bereich
    )

    $ziele = switch ($Bereich) {

        'Defender' {
            @(
                @{ Datei = 'windowsdefender://threatsettings' }   # Viren- & Bedrohungsschutz, Einstellungen
                @{ Datei = 'windowsdefender://threat' }           # Viren- & Bedrohungsschutz, Übersicht
                @{ Datei = 'ms-settings:windowsdefender' }        # Windows-Sicherheit allgemein
            )
        }

        'Firewall' {
            @(
                @{ Datei = 'windowsdefender://network' }                    # Firewall- & Netzwerkschutz
                @{ Datei = 'ms-settings:windowsdefender' }                  # Windows-Sicherheit allgemein
                @{ Datei = 'control.exe'; Argumente = 'firewall.cpl' }      # alte Systemsteuerung
            )
        }

        'Update' {
            @(
                @{ Datei = 'ms-settings:windowsupdate' }          # Windows Update
                @{ Datei = 'ms-settings:windowsupdate-action' }   # Windows Update + Suche starten
            )
        }
    }

    $geoeffnet = $false

    foreach ($ziel in $ziele) {
        try {
            if ($ziel.ContainsKey('Argumente')) {
                Start-Process -FilePath $ziel.Datei -ArgumentList $ziel.Argumente -ErrorAction Stop
            }
            else {
                Start-Process -FilePath $ziel.Datei -ErrorAction Stop
            }

            # Hat funktioniert: Schleife verlassen, die weiteren Ziele entfallen
            $geoeffnet = $true
            break
        }
        catch {
            # Diese Adresse gibt es auf diesem Windows nicht: naechstes Ziel versuchen
        }
    }

    if ($geoeffnet) {
        # Hinweis unten im Fenster anpassen, damit klar ist, wie es weitergeht
        # [ÄNDERUNG 3 - GEÄNDERT] kürzer, damit die Zeile auch bei grosser
        # Anzeigeskalierung ganz ins Fenster passt (der Bereichsname stand
        # vorher auch noch drin).
        $hinweis.Text = "ⓘ Einstellungen geöffnet - danach auf 'Erneut überprüfen' klicken."
    }
    else {
        [void][System.Windows.Forms.MessageBox]::Show(
            "Die Einstellungen konnten nicht automatisch geöffnet werden.`r`n`r`nBitte manuell öffnen:`r`n$($bereichsNamen[$Bereich])",
            "SecureCheck",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning)
    }

    return $geoeffnet
}

# [ÄNDERUNG - NEU] Führt EINE Prüffunktion aus Teil 1 aus und zeigt das
# Ergebnis in einer Kachel an. Die Prüffunktionen selbst bleiben unverändert.
function Show-Pruefergebnis {

    param(
        [string]$Funktion,   # Name der Prüffunktion aus Teil 1, z.B. 'Test-WindowsFirewall'
        $Kachel,             # Panel der Kachel (z.B. $funktion1)
        $StatusLabel,        # Status-Label in der Kachel (z.B. $funktion1Status)

        # [ÄNDERUNG 2 - NEU] Button der Kachel (z.B. $funktion1Button) und
        # Name des Bereichs ('Defender', 'Firewall' oder 'Update').
        $Button,
        [string]$Bereich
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
    # [ÄNDERUNG 3 - GEÄNDERT] vorher stand "Status: " vor den Texten. Das ist
    # weggefallen, damit der Text neben dem Button Platz hat (siehe Teil 2).
    if ($problem) {
        $StatusLabel.Text      = "Problem gefunden"
        $StatusLabel.ForeColor = $farbeProblemText
        $Kachel.BackColor      = $farbeProblemHintergrund
    }
    else {
        $StatusLabel.Text      = "In Ordnung"
        $StatusLabel.ForeColor = $farbeOkText
        $Kachel.BackColor      = $farbeOkHintergrund
    }

    # [ÄNDERUNG 2 - NEU] Der Button "Einstellungen öffnen" erscheint nur, wenn
    # ein Problem gefunden wurde. Ist alles in Ordnung, gibt es nichts zu
    # ändern und der Button bleibt unsichtbar.
    if ($Button) {
        $Button.Visible = $problem
    }

    # [ÄNDERUNG 2 - NEU] Ergebnis für den Button "Alle empfohlenen Funktionen
    # aktivieren" merken (siehe $problemGefunden weiter oben).
    if ($Bereich) {
        $problemGefunden[$Bereich] = $problem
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

    # [ÄNDERUNG 2 - NEU] Auch den unteren Button sperren und die drei
    # "Einstellungen öffnen"-Buttons ausblenden, solange geprüft wird.
    # Sonst zeigen sie noch das Ergebnis der letzten Überprüfung.
    $alleAktivieren.Enabled  = $false
    $funktion1Button.Visible = $false
    $funktion2Button.Visible = $false
    $funktion3Button.Visible = $false

    $trustScore.Text      = "..."
    $statusText.Text      = "Dein Gerät wird überprüft ..."
    # [ÄNDERUNG 3 - GEÄNDERT] vorher: "Status: wird geprüft ..."
    $funktion1Status.Text = "Wird geprüft ..."
    $funktion2Status.Text = "Wird geprüft ..."
    $funktion3Status.Text = "Wird geprüft ..."
    $hinweis.Text         = "ⓘ Überprüfung läuft ..."

    # [ÄNDERUNG 4 - NEU] Score-Ring und Farben zurücksetzen, solange geprüft
    # wird. Sonst würde der Ring noch das Ergebnis der letzten Überprüfung
    # anzeigen, während daneben "wird überprüft" steht.
    $script:kreisScore     = 0
    $trustScore.ForeColor  = $farbeNeutralText
    $statusText.ForeColor  = $farbeNeutralText
    $statusPanel.BackColor = $farbeNeutralHintergrund

    # Fenster sofort neu zeichnen, damit die Texte sichtbar sind, bevor die Prüfungen laufen
    $hauptForm.Refresh()

    try {
        # Kachel 1-3: Prüffunktionen aus Teil 1
        # [ÄNDERUNG 2 - GEÄNDERT] Neu kommen -Button und -Bereich dazu, damit
        # bei einem Problem der passende Button eingeblendet wird.
        Show-Pruefergebnis -Funktion 'Test-WindowsDefender' -Kachel $funktion1 -StatusLabel $funktion1Status -Button $funktion1Button -Bereich 'Defender'
        Show-Pruefergebnis -Funktion 'Test-WindowsFirewall' -Kachel $funktion2 -StatusLabel $funktion2Status -Button $funktion2Button -Bereich 'Firewall'
        Show-Pruefergebnis -Funktion 'Test-WindowsUpdate'   -Kachel $funktion3 -StatusLabel $funktion3Status -Button $funktion3Button -Bereich 'Update'

        # Trustscore aus Teil 3 berechnen und oben im Statusbereich anzeigen
        $ergebnis = Get-Trustscore

        # [ÄNDERUNG 4 - NEU] Die Farbe wird jetzt an mehreren Stellen gebraucht
        # (Zahl, Ring, Statustext), darum einmal umrechnen und merken.
        # ColorTranslator macht aus '#17734B' eine Farbe für Windows Forms.
        $scoreFarbe = [System.Drawing.ColorTranslator]::FromHtml($ergebnis.Color)

        $trustScore.Text      = "$($ergebnis.Trustscore)"
        # [ÄNDERUNG 4 - GEÄNDERT] vorher stand die Umrechnung direkt hier:
        # $trustScore.ForeColor = [System.Drawing.ColorTranslator]::FromHtml($ergebnis.Color)
        $trustScore.ForeColor = $scoreFarbe
        $statusText.Text      = $ergebnis.Status

        # [ÄNDERUNG 4 - NEU] Statustext einfärben - in Trustscore.ps1 macht
        # das die Zeile "$TxtStatus.Foreground = $Brush".
        $statusText.ForeColor = $scoreFarbe

        # [ÄNDERUNG 4 - NEU] Statusbereich einfärben wie die Kacheln
        # (hellgrün / hellorange / hellrot, passend zum Ergebnis).
        $statusPanel.BackColor = [System.Drawing.ColorTranslator]::FromHtml($ergebnis.Hintergrund)

        # [ÄNDERUNG 4 - NEU] Score-Ring aus Trustscore.ps1 füllen - in
        # Trustscore.ps1 sind das "$ScoreArc.Stroke = $Brush" und die
        # Berechnung des Kreisbogens. Invalidate() sagt Windows: diese Fläche
        # ist nicht mehr aktuell, bitte das Paint-Ereignis nochmals ausführen
        # (das Zeichnen selbst steht in Teil 2).
        $script:kreisScore = $ergebnis.Trustscore
        $script:kreisFarbe = $scoreFarbe
        $scoreKreis.Invalidate()

        # Der Hinweis "Beispielansicht" stimmt jetzt nicht mehr: es sind echte Ergebnisse.
        # [ÄNDERUNG 3 - GEÄNDERT] kürzer gefasst, sonst wird die Zeile bei
        # grosser Anzeigeskalierung abgeschnitten.
        $hinweis.Text = "ⓘ Letzte Überprüfung: $(Get-Date -Format 'dd.MM.yyyy HH:mm') – Details: Mauszeiger auf eine Kachel halten."
    }
    finally {
        # Egal ob erfolgreich oder nicht: Button und Mauszeiger wieder freigeben
        $erneutPruefen.Enabled = $true
        # [ÄNDERUNG 2 - NEU] auch den unteren Button wieder freigeben
        $alleAktivieren.Enabled = $true
        $hauptForm.Cursor       = [System.Windows.Forms.Cursors]::Default
    }
}

# [ÄNDERUNG 3 - NEU] Schriftgrössen in den drei Kacheln an die Kachelbreite
# anpassen. Das passiert einmal beim Start, bevor das Fenster erscheint.
# Als Referenz dient jeweils der längste Text, der später auftauchen kann.

foreach ($titel in @($funktion1Titel, $funktion2Titel, $funktion3Titel)) {
    [void](Set-PassendeSchrift -Steuerelement $titel -Referenztext 'Windows-Firewall' -MaxGroesse 13 -MinGroesse 8)
}

foreach ($status in @($funktion1Status, $funktion2Status, $funktion3Status)) {
    [void](Set-PassendeSchrift -Steuerelement $status -Referenztext 'Problem gefunden' -MaxGroesse 11 -MinGroesse 7)
}

foreach ($knopf in @($funktion1Button, $funktion2Button, $funktion3Button)) {
    [void](Set-PassendeSchrift -Steuerelement $knopf -Referenztext 'Einstellungen' -MaxGroesse 10 -MinGroesse 7 -Rand 16)
}

# [ÄNDERUNG 4 - NEU] Dasselbe für die drei Texte im Score-Ring. Der Platz im
# Kreis ist klein, darum ist das hier besonders wichtig: bei 150 %
# Anzeigeskalierung würde "von 100" sonst über den Ring hinausragen.
# Referenztext ist jeweils der längste Fall ("100" bei drei Stellen).
[void](Set-PassendeSchrift -Steuerelement $scoreTitel        -Referenztext 'Score'   -MaxGroesse 8  -MinGroesse 6  -Rand 2)
[void](Set-PassendeSchrift -Steuerelement $trustScore        -Referenztext '100'     -MaxGroesse 21 -MinGroesse 10 -Rand 4)
[void](Set-PassendeSchrift -Steuerelement $scoreBeschriftung -Referenztext 'von 100' -MaxGroesse 8  -MinGroesse 6  -Rand 2)

# [ÄNDERUNG - NEU] Beim Öffnen des Hauptfensters automatisch überprüfen
$hauptForm.Add_Shown({
    Update-Sicherheitsanzeige
})

# [ÄNDERUNG - NEU] Button "Erneut überprüfen" führt die Überprüfung noch einmal aus
$erneutPruefen.Add_Click({
    Update-Sicherheitsanzeige
})

# [ÄNDERUNG 2 - NEU] Die drei Buttons in den Kacheln öffnen die Einstellungen
# des jeweiligen Bereichs. Der Klick kann erst hier verknüpft werden, weil
# Open-Einstellungen weiter oben in Teil 4 definiert wird.
$funktion1Button.Add_Click({ [void](Open-Einstellungen -Bereich 'Defender') })
$funktion2Button.Add_Click({ [void](Open-Einstellungen -Bereich 'Firewall') })
$funktion3Button.Add_Click({ [void](Open-Einstellungen -Bereich 'Update')   })

# [ÄNDERUNG 2 - NEU] Button "Alle empfohlenen Funktionen aktivieren".
# SecureCheck schaltet die Funktionen NICHT selber ein: Virenschutz und
# Firewall per Skript umzustellen braucht Administrator-Rechte und ist ein
# Eingriff, den der Benutzer bewusst machen soll. Der Button öffnet darum
# nach einer Rückfrage die Einstellungen aller Bereiche mit einem Problem.
$alleAktivieren.Add_Click({

    # Welche Bereiche haben bei der letzten Überprüfung ein Problem gemeldet?
    $offen = @($bereichsReihenfolge | Where-Object { $problemGefunden[$_] })

    # Nichts zu tun: kurze Rückmeldung und fertig
    if ($offen.Count -eq 0) {
        [void][System.Windows.Forms.MessageBox]::Show(
            "Es wurde kein Problem gefunden - es muss nichts aktiviert werden.",
            "SecureCheck",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }

    # Liste der Seiten, die geöffnet werden (eine pro Zeile)
    $liste = ($offen | ForEach-Object { " - " + $bereichsNamen[$_] }) -join "`r`n"

    $antwort = [System.Windows.Forms.MessageBox]::Show(
        "SecureCheck kann die Funktionen nicht selber einschalten. Es öffnet dafür die passenden Windows-Einstellungen:`r`n`r`n$liste`r`n`r`nDie Seiten erscheinen nacheinander. Fortfahren?",
        "SecureCheck",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question)

    if ($antwort -ne [System.Windows.Forms.DialogResult]::Yes) {
        return
    }

    foreach ($bereich in $offen) {
        [void](Open-Einstellungen -Bereich $bereich)

        # Kurz warten, damit Windows die Fenster nacheinander aufbauen kann
        Start-Sleep -Milliseconds 600
    }

    $hinweis.Text = "ⓘ Einstellungen geöffnet - nach den Änderungen auf 'Erneut überprüfen' klicken."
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
