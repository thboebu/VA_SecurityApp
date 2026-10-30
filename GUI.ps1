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
# Logo: Schild mit Häkchen als Textsymbol Ver.1
# --------------------------------------------

$logo = New-Object System.Windows.Forms.Label
$logo.Text = "🛡"
$logo.Location = New-Object System.Drawing.Point(30, 25)
$logo.Size = New-Object System.Drawing.Size(75, 75)
$logo.Font = New-Object System.Drawing.Font(
    "Segoe UI Emoji", 42, [System.Drawing.FontStyle]::Regular
)
$logo.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$logo.ForeColor = [System.Drawing.Color]::FromArgb(23, 107, 67)

$form.Controls.Add($logo)

#Ver.2 
# Logo - vorerst ein einfaches Schildsymbol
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

#V3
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
# App-Name v.1
# --------------------------------------------

$titel = New-Object System.Windows.Forms.Label
$titel.Text = "SecureCheck"
$titel.Location = New-Object System.Drawing.Point(125, 30)
$titel.Size = New-Object System.Drawing.Size(700, 45)
$titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 27, [System.Drawing.FontStyle]::Bold
)
$titel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

$form.Controls.Add($titel)

#Ver. 2 mehr platzt verschaffen
# App-Name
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

#Ver3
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
# Erklärung Ver.1
# --------------------------------------------

$beschreibung = New-Object System.Windows.Forms.Label
$beschreibung.Text = "Überprüfe die Sicherheit deines Windows-Geräts." +
    "`r`nSecureCheck hilft dir, wichtige Sicherheitsfunktionen zu kontrollieren."
$beschreibung.Location = New-Object System.Drawing.Point(80, 280)
$beschreibung.Size = New-Object System.Drawing.Size(840, 100)
$beschreibung.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16, [System.Drawing.FontStyle]::Regular
)
$beschreibung.ForeColor = [System.Drawing.Color]::FromArgb(50, 65, 56)
$beschreibung.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$form.Controls.Add($beschreibung)

#ver.2
Schritt 3: Beschreibung vollständig anzeigen
Suche den Abschnitt # Erklärung und ersetze ihn durch:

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
# Titel im Hauptfenster
# --------------------------------------------

$hauptTitel = New-Object System.Windows.Forms.Label
$hauptTitel.Text = "SecureCheck - Sicherheitsübersicht"
$hauptTitel.Location = New-Object System.Drawing.Point(40, 35)
$hauptTitel.Size = New-Object System.Drawing.Size(920, 60)
$hauptTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 24, [System.Drawing.FontStyle]::Bold
)
$hauptTitel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

$hauptForm.Controls.Add($hauptTitel)

# --------------------------------------------
# Erklärung im Hauptfenster
# --------------------------------------------

$hauptText = New-Object System.Windows.Forms.Label
$hauptText.Text = "Willkommen! Hier wird später dein Trust Score und der Sicherheitsstatus angezeigt."
$hauptText.Location = New-Object System.Drawing.Point(50, 130)
$hauptText.Size = New-Object System.Drawing.Size(900, 100)
$hauptText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15, [System.Drawing.FontStyle]::Regular
)
$hauptText.ForeColor = [System.Drawing.Color]::FromArgb(50, 65, 56)
$hauptText.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$hauptForm.Controls.Add($hauptText)

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

[void]$hauptForm.ShowDialog()

