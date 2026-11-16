# ============================================
# SecureCheck - Grafische Benutzeroberfläche
# Schritt 1: Grundfenster
# ============================================
#
# ÄNDERUNGEN IN DIESER VERSION (nur Optik, keine Funktion):
#   1. Jede Sicherheitsfunktion (1-3) hat jetzt rechts einen
#      "Einstellungen"-Button - so wie auf dem Beispielbild.
#   2. Die Titel- und Status-Beschriftungen in den Kacheln wurden
#      schmaler gemacht, damit sie nicht unter dem Button liegen.
#      (Breite 330 -> 195 Pixel)
#   Alle neuen Stellen sind mit "NEU:" oder "GEÄNDERT:" markiert.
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
# GEÄNDERT: Breite von 330 auf 195 verkleinert,
# damit rechts Platz für den neuen Einstellungen-Button ist
$funktion1Titel.Size = New-Object System.Drawing.Size(195, 30)
$funktion1Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion1.Controls.Add($funktion1Titel)

# Status Platzhalter
$funktion1Status = New-Object System.Windows.Forms.Label
$funktion1Status.Text = "Status: Platzhalter"
$funktion1Status.Location = New-Object System.Drawing.Point(90, 50)
# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion1Status.Size = New-Object System.Drawing.Size(195, 30)
$funktion1Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion1.Controls.Add($funktion1Status)

# NEU: Einstellungen-Button für Funktion 1
# Nur die Optik - der Button macht beim Klicken noch nichts.
$funktion1Button = New-Object System.Windows.Forms.Button
$funktion1Button.Text = "Einstellungen"
# Position im Panel: rechts, vertikal mittig (Panel ist 450x100 gross)
$funktion1Button.Location = New-Object System.Drawing.Point(300, 29)
$funktion1Button.Size = New-Object System.Drawing.Size(130, 42)
$funktion1Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion1Button.BackColor = [System.Drawing.Color]::White
# Schrift- und Rahmenfarbe passend zum Status (grün = alles in Ordnung)
$funktion1Button.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
$funktion1Button.FlatStyle = "Flat"
$funktion1Button.FlatAppearance.BorderSize = 1
$funktion1Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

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
$funktion2Titel.Text = "Funktion 2"
$funktion2Titel.Location = New-Object System.Drawing.Point(90, 15)
# GEÄNDERT: Breite von 330 auf 195 verkleinert (Platz für den Button)
$funktion2Titel.Size = New-Object System.Drawing.Size(195, 30)
$funktion2Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion2.Controls.Add($funktion2Titel)

# Status Platzhalter
$funktion2Status = New-Object System.Windows.Forms.Label
$funktion2Status.Text = "Status: Platzhalter"
$funktion2Status.Location = New-Object System.Drawing.Point(90, 50)
# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion2Status.Size = New-Object System.Drawing.Size(195, 30)
$funktion2Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

$funktion2.Controls.Add($funktion2Status)

# NEU: Einstellungen-Button für Funktion 2 (nur Optik, keine Funktion)
$funktion2Button = New-Object System.Windows.Forms.Button
$funktion2Button.Text = "Einstellungen"
$funktion2Button.Location = New-Object System.Drawing.Point(300, 29)
$funktion2Button.Size = New-Object System.Drawing.Size(130, 42)
$funktion2Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion2Button.BackColor = [System.Drawing.Color]::White
$funktion2Button.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)
$funktion2Button.FlatStyle = "Flat"
$funktion2Button.FlatAppearance.BorderSize = 1
$funktion2Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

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
$funktion3Titel.Text = "Funktion 3"
$funktion3Titel.Location = New-Object System.Drawing.Point(90, 15)
# GEÄNDERT: Breite von 330 auf 195 verkleinert (Platz für den Button)
$funktion3Titel.Size = New-Object System.Drawing.Size(195, 30)
$funktion3Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

$funktion3.Controls.Add($funktion3Titel)

# Status Platzhalter
$funktion3Status = New-Object System.Windows.Forms.Label
$funktion3Status.Text = "Status: Platzhalter"
$funktion3Status.Location = New-Object System.Drawing.Point(90, 50)
# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion3Status.Size = New-Object System.Drawing.Size(195, 30)
$funktion3Status.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

$funktion3.Controls.Add($funktion3Status)

# NEU: Einstellungen-Button für Funktion 3 (nur Optik, keine Funktion)
# Hier in Orange, weil diese Kachel den Zustand "Problem gefunden" zeigt
# - genau so wie auf dem Beispielbild.
$funktion3Button = New-Object System.Windows.Forms.Button
$funktion3Button.Text = "Einstellungen"
$funktion3Button.Location = New-Object System.Drawing.Point(300, 29)
$funktion3Button.Size = New-Object System.Drawing.Size(130, 42)
$funktion3Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)
$funktion3Button.BackColor = [System.Drawing.Color]::White
$funktion3Button.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)
$funktion3Button.FlatStyle = "Flat"
$funktion3Button.FlatAppearance.BorderSize = 1
$funktion3Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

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
$hinweis.ForeColor = [System.Drawing.Color]::FromArgb(100, 120, 130)

$hauptForm.Controls.Add($hinweis)

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

[void]$hauptForm.ShowDialog()
