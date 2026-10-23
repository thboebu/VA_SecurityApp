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
$form.Size = New-Object System.Drawing.Size(1000, 700)
$form.StartPosition = "CenterScreen"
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
# Fenster anzeigen
# --------------------------------------------

[void]$form.ShowDialog()
