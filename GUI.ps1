# ============================================
# SecureCheck - Grafische Benutzeroberfläche
# Schritt 1: Grundfenster
# ============================================
#
# DIESE VERSION: Der Code ist genau derselbe wie vorher.
# Dazugekommen sind nur Kommentare - also die Zeilen, die mit
# einem # beginnen. Alles nach einem # ignoriert PowerShell
# beim Ausführen. Es wurde KEINE Funktion und KEIN Wert
# verändert.
#
# --------------------------------------------
# Grundbegriffe, die unten immer wieder vorkommen
# --------------------------------------------
#
# $name = ...            Eine Variable. Das Dollarzeichen gehört
#                        in PowerShell immer zum Variablennamen.
#
# New-Object Klasse      Erzeugt ein neues Objekt aus einer
#                        .NET-Klasse (z. B. ein Fenster, einen
#                        Button, eine Farbe). Das Ergebnis wird
#                        in einer Variablen gespeichert.
#
# $objekt.Eigenschaft    Eine Eigenschaft des Objekts setzen oder
#   = Wert               lesen (z. B. Text, Grösse, Farbe).
#
# $objekt.Methode()      Eine Aktion auf dem Objekt ausführen
#                        (z. B. .Add(), .Start(), .Dispose()).
#
# Point(x, y)            Position: x = Abstand von links,
#                        y = Abstand von oben, in Pixeln.
#                        Der Ursprung (0,0) ist oben links.
#
# Size(breite, hoehe)    Grösse in Pixeln.
#
# FromArgb(r, g, b)      Eine Farbe aus Rot-, Grün- und Blauanteil,
#                        je 0 bis 255 (255,255,255 = weiss).
#
# .Controls.Add($x)      Steuerelement $x in ein Fenster oder in
#                        ein Panel einhängen. Ohne diese Zeile ist
#                        das Element erzeugt, aber unsichtbar.
#
# [Klasse]::Wert         Ein fester vorgegebener Wert aus einer
#                        .NET-Klasse (eine sogenannte Enumeration),
#                        z. B. eine Schriftart-Variante oder eine
#                        Textausrichtung.
# ============================================


# --------------------------------------------
# Benötigte .NET-Bibliotheken laden
# --------------------------------------------

# Add-Type lädt eine .NET-Bibliothek in die aktuelle
# PowerShell-Sitzung nach. System.Windows.Forms liefert alles
# für Fenster: Form, Label, Button, ProgressBar, Timer ...
Add-Type -AssemblyName System.Windows.Forms

# System.Drawing liefert das "Optische": Farben, Schriften,
# Positionen, Grössen und die Zeichenfunktionen (für den
# Score-Kreis weiter unten).
Add-Type -AssemblyName System.Drawing

# Sorgt dafür, dass Buttons, Fortschrittsbalken usw. im
# modernen Windows-Design dargestellt werden statt im alten
# grauen Stil. Muss aufgerufen werden, bevor das erste Fenster
# angezeigt wird.
[System.Windows.Forms.Application]::EnableVisualStyles()

# --------------------------------------------
# Hauptfenster erstellen
# --------------------------------------------

# Ein leeres Fenster (Form) erzeugen und in $form speichern.
# Ab hier wird dieses Fenster über $form Schritt für Schritt
# konfiguriert.
$form = New-Object System.Windows.Forms.Form

# Text in der Titelleiste des Fensters.
$form.Text = "SecureCheck - Dein Windows-Sicherheitshelfer"

# ClientSize = Innenfläche des Fensters in Pixeln (ohne
# Titelleiste und Rahmen). 1000 breit, 700 hoch.
$form.ClientSize = New-Object System.Drawing.Size(1000, 700)

# Fenster beim Start in der Mitte des Bildschirms anzeigen.
$form.StartPosition = "CenterScreen"

# Fensterrahmen mit einfacher Linie und ohne Möglichkeit,
# die Grösse mit der Maus zu ziehen.
$form.FormBorderStyle = "FixedSingle"

# Maximieren-Schaltfläche deaktivieren ($false = aus).
$form.MaximizeBox = $false

# Blendet die ganze Schaltflächengruppe oben rechts aus
# (Minimieren / Maximieren / Schliessen). Dieses Ladefenster
# soll man also nicht von Hand schliessen können - es schliesst
# sich selbst, wenn der Ladebalken fertig ist.
$form.ControlBox = $false

# Hintergrundfarbe des Fensters: ein sehr helles Grün-Weiss.
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 249, 246)

# Kleinste erlaubte Fenstergrösse. Wirkt hier kaum, weil das
# Fenster durch FixedSingle sowieso nicht veränderbar ist.
$form.MinimumSize = New-Object System.Drawing.Size(800, 600)

# Schrift für die Oberfläche
# Standardschrift des Fensters. Alle Steuerelemente im Fenster
# übernehmen diese Schrift, solange sie keine eigene setzen.
# Reihenfolge der Werte: Schriftname, Schriftgrösse in Punkt, Stil.
$form.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)

# --------------------------------------------
# Logo: Schild mit Häkchen als Textsymbol
# --------------------------------------------

# Ein Label ist ein Textfeld, das nur anzeigt und nicht
# bearbeitet werden kann. Hier wird es als "Bild" benutzt,
# indem ein Symbolzeichen hineingeschrieben wird.
$logo = New-Object System.Windows.Forms.Label

# Das Schild-Symbol als Text. Kein Bilddatei nötig - das
# Zeichen kommt aus der Schriftart.
$logo.Text = "🛡"

# Position im Fenster: 30 Pixel von links, 30 von oben.
$logo.Location = New-Object System.Drawing.Point(30, 30)

# Grösse des Labels: 75 x 75 Pixel (quadratisch, damit das
# Symbol mittig sitzt).
$logo.Size = New-Object System.Drawing.Size(75, 75)

# Eigene Schrift nur für dieses Label. "Segoe UI Symbol"
# enthält Symbolzeichen, 36 Punkt macht das Schild gross.
$logo.Font = New-Object System.Drawing.Font(
    "Segoe UI Symbol", 36, [System.Drawing.FontStyle]::Regular
)

# Text waagrecht und senkrecht in der Mitte des Labels
# ausrichten.
$logo.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# AutoSize aus: Das Label behält die oben gesetzte Grösse und
# passt sich nicht automatisch an den Text an.
$logo.AutoSize = $false

# Label ins Fenster einhängen - erst jetzt wird es sichtbar.
$form.Controls.Add($logo)

# --------------------------------------------
# App-Name
# --------------------------------------------

# Label für den grossen Produktnamen erzeugen.
$titel = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$titel.Text = "SecureCheck"

# Position: rechts neben dem Logo (125 von links), 25 von oben.
$titel.Location = New-Object System.Drawing.Point(125, 25)

# Grösse: bewusst breit (700), damit der Text Platz hat.
$titel.Size = New-Object System.Drawing.Size(700, 55)

# Grosse, fette Schrift für den Namen (26 Punkt, Bold).
$titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 26, [System.Drawing.FontStyle]::Bold
)

# Feste Grösse behalten, nicht automatisch anpassen.
$titel.AutoSize = $false

# Text senkrecht mittig, waagrecht linksbündig - so steht er
# auf gleicher Höhe wie das Logo daneben.
$titel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft

# Schriftfarbe: dunkles Grün.
$titel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

# Label ins Fenster einhängen.
$form.Controls.Add($titel)

# --------------------------------------------
# Untertitel
# --------------------------------------------

# Label für die kurze Beschreibung unter dem Namen.
$untertitel = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$untertitel.Text = "Dein Windows-Sicherheitshelfer"

# Position: knapp unter dem Titel (80 von oben).
$untertitel.Location = New-Object System.Drawing.Point(130, 80)

# Grösse des Labels.
$untertitel.Size = New-Object System.Drawing.Size(700, 35)

# Kleinere, normale Schrift (15 Punkt, nicht fett).
$untertitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15, [System.Drawing.FontStyle]::Regular
)

# Schriftfarbe: gedämpftes Grau-Grün, damit der Untertitel
# weniger stark wirkt als der Titel.
$untertitel.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

# Label ins Fenster einhängen.
$form.Controls.Add($untertitel)

# --------------------------------------------
# Trennlinie
# --------------------------------------------

# Ein Panel ist eine leere Fläche. Macht man es nur 2 Pixel
# hoch und färbt es ein, sieht es wie eine Linie aus.
$linie = New-Object System.Windows.Forms.Panel

# Position: linker Rand 30, Höhe 130 (unter dem Kopfbereich).
$linie.Location = New-Object System.Drawing.Point(30, 130)

# Grösse: 920 breit, 2 hoch - daraus entsteht der Linieneffekt.
$linie.Size = New-Object System.Drawing.Size(920, 2)

# Farbe der Linie: helles Grün-Grau.
$linie.BackColor = [System.Drawing.Color]::FromArgb(200, 220, 207)

# Panel ins Fenster einhängen.
$form.Controls.Add($linie)

# --------------------------------------------
# Willkommenstext
# --------------------------------------------

# Label für die grosse Begrüssung in der Fenstermitte.
$willkommen = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$willkommen.Text = "Willkommen bei SecureCheck!"

# Position des Labels.
$willkommen.Location = New-Object System.Drawing.Point(50, 190)

# Grösse: fast die ganze Fensterbreite (880), damit der Text
# darin zentriert werden kann.
$willkommen.Size = New-Object System.Drawing.Size(880, 60)

# Sehr grosse, fette Schrift (25 Punkt, Bold).
$willkommen.Font = New-Object System.Drawing.Font(
    "Segoe UI", 25, [System.Drawing.FontStyle]::Bold
)

# Schriftfarbe: dunkles Grün wie beim Titel.
$willkommen.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

# Text waagrecht und senkrecht mittig im Label - dadurch
# erscheint die Begrüssung zentriert im Fenster.
$willkommen.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Label ins Fenster einhängen.
$form.Controls.Add($willkommen)

# --------------------------------------------
# Erklärung
# --------------------------------------------

# Erklärung
# Label für den zweizeiligen Erklärungstext.
$beschreibung = New-Object System.Windows.Forms.Label

# Der Text. `r`n ist der Zeilenumbruch in PowerShell
# (Wagenrücklauf + neue Zeile). Wichtig: Es braucht doppelte
# Anführungszeichen, in einfachen würde `r`n wörtlich
# ausgegeben werden.
$beschreibung.Text = "Überprüfe die Sicherheit deines Windows-Geräts.`r`nSecureCheck hilft dir, wichtige Sicherheitsfunktionen zu kontrollieren."

# Position des Labels.
$beschreibung.Location = New-Object System.Drawing.Point(60, 290)

# Grösse: 110 Pixel hoch, damit beide Textzeilen Platz haben.
$beschreibung.Size = New-Object System.Drawing.Size(860, 110)

# Normale Schrift in 15 Punkt.
$beschreibung.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15, [System.Drawing.FontStyle]::Regular
)

# Schriftfarbe: dunkles Grau-Grün.
$beschreibung.ForeColor = [System.Drawing.Color]::FromArgb(50, 65, 56)

# Beide Zeilen mittig ausrichten.
$beschreibung.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Feste Grösse behalten.
$beschreibung.AutoSize = $false

# Label ins Fenster einhängen.
$form.Controls.Add($beschreibung)

# --------------------------------------------
# Ladebalken am unteren Rand
# --------------------------------------------

# Label für den Text über dem Ladebalken ("SecureCheck wird
# gestartet..." bzw. später "Bereit!").
$ladeText = New-Object System.Windows.Forms.Label

# Starttext. Wird im Timer weiter unten auf "Bereit!" geändert.
$ladeText.Text = "SecureCheck wird gestartet..."

# Position: 555 von oben, also im unteren Fensterbereich.
$ladeText.Location = New-Object System.Drawing.Point(200, 555)

# Grösse: gleich breit wie der Ladebalken darunter (600),
# damit die Zentrierung übereinander passt.
$ladeText.Size = New-Object System.Drawing.Size(600, 30)

# Normale Schrift in 12 Punkt.
$ladeText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)

# Schriftfarbe: gedämpftes Grau-Grün.
$ladeText.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

# Text mittig ausrichten.
$ladeText.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Label ins Fenster einhängen.
$form.Controls.Add($ladeText)

# Eine ProgressBar ist der fertige Windows-Fortschrittsbalken.
$ladebalken = New-Object System.Windows.Forms.ProgressBar

# Position: direkt unter dem Ladetext.
$ladebalken.Location = New-Object System.Drawing.Point(200, 590)

# Grösse: 600 breit, 22 hoch.
$ladebalken.Size = New-Object System.Drawing.Size(600, 22)

# Kleinster Wert der Skala (leerer Balken).
$ladebalken.Minimum = 0

# Grösster Wert der Skala (voller Balken).
$ladebalken.Maximum = 100

# Startwert: 0, der Balken ist am Anfang also leer.
$ladebalken.Value = 0

# Darstellung als durchgehender Balken. Alternative wäre
# "Blocks" (einzelne Klötzchen) oder "Marquee" (endlos
# laufend, ohne konkreten Wert).
$ladebalken.Style = "Continuous"

# Ladebalken ins Fenster einhängen.
$form.Controls.Add($ladebalken)

# --------------------------------------------
# Prozentanzeige
# --------------------------------------------

# Label, das den Fortschritt zusätzlich als Zahl zeigt.
$prozentText = New-Object System.Windows.Forms.Label

# Starttext, passend zum Startwert 0 des Ladebalkens.
$prozentText.Text = "0 %"

# Position: unter dem Ladebalken.
$prozentText.Location = New-Object System.Drawing.Point(200, 615)

# Gleiche Breite wie der Balken, damit die Zahl mittig darunter
# steht.
$prozentText.Size = New-Object System.Drawing.Size(600, 30)

# Etwas kleinere Schrift (11 Punkt).
$prozentText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)

# Schriftfarbe: gedämpftes Grau-Grün.
$prozentText.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

# Text mittig ausrichten.
$prozentText.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Label ins Fenster einhängen.
$form.Controls.Add($prozentText)

# --------------------------------------------
# Ladeanimation
# --------------------------------------------

# Ein Timer löst in regelmässigen Abständen ein Ereignis aus.
# Damit wird der Ladebalken Schritt für Schritt weitergesetzt,
# ohne dass das Fenster blockiert.
$ladeTimer = New-Object System.Windows.Forms.Timer

# Abstand zwischen zwei Timer-Durchläufen in Millisekunden.
# 40 ms bedeutet 25 Durchläufe pro Sekunde.
$ladeTimer.Interval = 40

# Timer für die kurze Pause bei 100 %
# Zweiter Timer: wartet nach dem Erreichen von 100 % noch
# einen Moment, damit man "Bereit!" überhaupt lesen kann.
$abschlussTimer = New-Object System.Windows.Forms.Timer

# 500 ms = eine halbe Sekunde Pause.
$abschlussTimer.Interval = 500

# Add_Tick legt fest, welcher Code bei jedem Timer-Durchlauf
# ausgeführt wird. Der Code steht in geschweiften Klammern -
# das nennt man einen Scriptblock.
$ladeTimer.Add_Tick({
    # -lt heisst "less than", also kleiner als.
    # Nur weiterzählen, solange der Balken noch nicht voll ist.
    if ($ladebalken.Value -lt 100) {
        # Aktuellen Wert um 2 erhöhen. [Math]::Min(100, ...)
        # nimmt den kleineren der beiden Werte und verhindert
        # so, dass der Wert über 100 steigt (das würde einen
        # Fehler auslösen).
        $neuerWert = [Math]::Min(100, $ladebalken.Value + 2)

        # Den neuen Wert in den Balken schreiben - der Balken
        # wird dadurch optisch länger.
        $ladebalken.Value = $neuerWert

        # Denselben Wert als Text anzeigen. In doppelten
        # Anführungszeichen wird $neuerWert durch die Zahl
        # ersetzt.
        $prozentText.Text = "$neuerWert %"
    }

    # -ge heisst "greater or equal", also grösser oder gleich.
    # Prüfen, ob der Balken jetzt voll ist.
    if ($ladebalken.Value -ge 100) {
        # Timer anhalten, damit er nicht endlos weiterläuft.
        $ladeTimer.Stop()

        # Text über dem Balken austauschen.
        $ladeText.Text = "Bereit!"

        # Den zweiten Timer starten (halbe Sekunde Pause).
        $abschlussTimer.Start()
    }
})

# Code für den Abschluss-Timer: läuft einmal, 500 ms nachdem
# der Balken voll war.
$abschlussTimer.Add_Tick({
    # Sofort anhalten, sonst würde dieser Block alle 500 ms
    # erneut ausgeführt.
    $abschlussTimer.Stop()

    # Ladefenster schliessen. Dadurch läuft das Skript nach
    # ShowDialog() weiter - und das Hauptfenster wird aufgebaut.
    $form.Close()
})

# Timer erst starten, wenn das Fenster sichtbar ist
# Das Ereignis Shown tritt ein, sobald das Fenster fertig
# aufgebaut und sichtbar ist. Startet man den Timer früher,
# läuft der Balken schon, bevor man etwas sieht.
$form.Add_Shown({
    $ladeTimer.Start()
})

# Timer aufräumen, wenn das Fenster geschlossen wird
# FormClosed tritt ein, nachdem das Fenster geschlossen wurde.
$form.Add_FormClosed({
    # Beide Timer sicher anhalten.
    $ladeTimer.Stop()
    $abschlussTimer.Stop()

    # Dispose() gibt die Ressourcen der Timer wieder frei.
    # Das gehört zum sauberen Programmieren: Objekte, die
    # Systemressourcen belegen, am Ende freigeben.
    $ladeTimer.Dispose()
    $abschlussTimer.Dispose()
})

# --------------------------------------------
# Fenster anzeigen
# --------------------------------------------

# ShowDialog() zeigt das Fenster an und hält das Skript an
# dieser Stelle an, bis das Fenster geschlossen wird (modal).
# [void] davor verwirft den Rückgabewert (z. B. "Cancel"),
# damit er nicht in der Konsole ausgegeben wird.
[void]$form.ShowDialog()

# --------------------------------------------
# Zweites Fenster: SecureCheck-Hauptapp
# --------------------------------------------

# Neues, zweites Fenster für die eigentliche Übersicht.
# Dieser Code wird erst erreicht, wenn das Ladefenster oben
# geschlossen wurde.
$hauptForm = New-Object System.Windows.Forms.Form

# Text in der Titelleiste.
$hauptForm.Text = "SecureCheck - Sicherheitsübersicht"

# Innenfläche: gleich gross wie das Ladefenster.
$hauptForm.ClientSize = New-Object System.Drawing.Size(1000, 700)

# Fenster mittig auf dem Bildschirm anzeigen.
$hauptForm.StartPosition = "CenterScreen"

# Rahmen mit fester Grösse.
$hauptForm.FormBorderStyle = "FixedSingle"

# Maximieren-Schaltfläche deaktivieren. ControlBox wird hier
# NICHT ausgeschaltet - dieses Fenster darf man also über das
# Kreuz schliessen.
$hauptForm.MaximizeBox = $false

# Hintergrundfarbe wie beim Ladefenster, damit der Übergang
# ruhig wirkt.
$hauptForm.BackColor = [System.Drawing.Color]::FromArgb(245, 249, 246)

# Standardschrift des Fensters.
$hauptForm.Font = New-Object System.Drawing.Font(
    "Segoe UI", 12, [System.Drawing.FontStyle]::Regular
)

# --------------------------------------------
# NEU: Trustscore-Anzeige - Werte festlegen
# --------------------------------------------
#
# WICHTIG: Das ist nur ein Platzhalter-Wert für die Optik.
# Es wird noch nichts wirklich geprüft. Zum Ausprobieren
# einfach eine andere Zahl zwischen 0 und 100 eintragen -
# Kreis, Farbe und Statuswort passen sich automatisch an.

# Der angezeigte Punktestand. Diese Variable wird weiter unten
# an drei Stellen verwendet: für die Farbe, für das Statuswort
# und für die Länge des farbigen Bogens.
$trustscoreAnzeige = 100

# Farbe und Statuswort passend zum Wert bestimmen
# (gleiche Abstufung wie geplant: ab 90 gut, ab 70 mittel, sonst kritisch)
# if / elseif / else: PowerShell prüft die Bedingungen von oben
# nach unten und führt nur den ersten passenden Block aus.
if ($trustscoreAnzeige -ge 90) {
    # Ab 90 Punkten: grün.
    $scoreFarbe = [System.Drawing.Color]::FromArgb(23, 115, 75)      # Grün

    # Passendes Wort zur Farbe.
    $statusWort = "Gut"
}
# elseif wird nur geprüft, wenn die Bedingung oben nicht
# zutraf - der Wert ist hier also sicher unter 90.
elseif ($trustscoreAnzeige -ge 70) {
    # 70 bis 89 Punkte: orange.
    $scoreFarbe = [System.Drawing.Color]::FromArgb(200, 80, 20)      # Orange

    # Passendes Wort zur Farbe.
    $statusWort = "Noch nicht optimal"
}
# else greift in allen übrigen Fällen, also unter 70 Punkten.
else {
    # Unter 70 Punkten: rot.
    $scoreFarbe = [System.Drawing.Color]::FromArgb(200, 45, 45)      # Rot

    # Passendes Wort zur Farbe.
    $statusWort = "Kritisch"
}

# Farbe für den hellen Teil des Rings (der "fehlende" Rest)
# Dieser Ring wird immer als ganzer Kreis gezeichnet; der
# farbige Bogen liegt dann darüber.
$ringFarbe = [System.Drawing.Color]::FromArgb(213, 231, 220)

# --------------------------------------------
# Logo
# --------------------------------------------

# Label für das Schild-Symbol im Kopfbereich.
$hauptLogo = New-Object System.Windows.Forms.Label

# Das Symbolzeichen als Text.
$hauptLogo.Text = "🛡"

# Position oben links.
$hauptLogo.Location = New-Object System.Drawing.Point(30, 15)

# Grösse: 55 x 55 Pixel - etwas kleiner als im Ladefenster,
# weil der Kopfbereich hier kompakter ist.
$hauptLogo.Size = New-Object System.Drawing.Size(55, 55)

# Symbolschrift in 30 Punkt. Hier wird der Stil nicht
# angegeben - dann gilt automatisch Regular.
$hauptLogo.Font = New-Object System.Drawing.Font(
    "Segoe UI Symbol", 30
)

# Symbol mittig im Label ausrichten.
$hauptLogo.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Label ins Hauptfenster einhängen.
$hauptForm.Controls.Add($hauptLogo)

# --------------------------------------------
# Titel
# --------------------------------------------

# Label für den Produktnamen.
$hauptTitel = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$hauptTitel.Text = "SecureCheck"

# Position rechts neben dem Logo.
$hauptTitel.Location = New-Object System.Drawing.Point(90, 15)

# Grösse des Labels.
$hauptTitel.Size = New-Object System.Drawing.Size(700, 50)

# Fette Schrift in 20 Punkt - kleiner als im Ladefenster.
$hauptTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 20, [System.Drawing.FontStyle]::Bold
)

# Schriftfarbe: dunkles Grün.
$hauptTitel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

# Label ins Hauptfenster einhängen.
$hauptForm.Controls.Add($hauptTitel)

# --------------------------------------------
# Untertitel
# --------------------------------------------

# Label für die Zeile unter dem Produktnamen.
$hauptUntertitel = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$hauptUntertitel.Text = "Dein Windows-Sicherheitshelfer"

# Position: knapp unter dem Titel.
$hauptUntertitel.Location = New-Object System.Drawing.Point(95, 60)

# Grösse des Labels.
$hauptUntertitel.Size = New-Object System.Drawing.Size(700, 35)

# Schrift in 15 Punkt, ohne Stilangabe also Regular.
$hauptUntertitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 15
)

# Schriftfarbe: gedämpftes Grau-Grün.
$hauptUntertitel.ForeColor = [System.Drawing.Color]::FromArgb(67, 89, 76)

# Label ins Hauptfenster einhängen.
$hauptForm.Controls.Add($hauptUntertitel)

# --------------------------------------------
# Trennlinie
# --------------------------------------------

# Wieder ein flaches Panel als Trennlinie.
$hauptLinie = New-Object System.Windows.Forms.Panel

# Position unter dem Kopfbereich.
$hauptLinie.Location = New-Object System.Drawing.Point(30, 105)

# 920 breit, 2 hoch.
$hauptLinie.Size = New-Object System.Drawing.Size(920, 2)

# Farbe der Linie.
$hauptLinie.BackColor = [System.Drawing.Color]::FromArgb(200, 220, 207)

# Panel ins Hauptfenster einhängen.
$hauptForm.Controls.Add($hauptLinie)

# --------------------------------------------
# Sicherheitsstatus / Trust Score
# --------------------------------------------

# Panel als "Kachel" für den Statusbereich. Ein Panel kann
# selbst weitere Steuerelemente enthalten - deren Positionen
# zählen dann ab der linken oberen Ecke des Panels, nicht
# ab dem Fensterrand.
$statusPanel = New-Object System.Windows.Forms.Panel

# Position der Kachel im Fenster.
$statusPanel.Location = New-Object System.Drawing.Point(30, 125)

# Grösse der Kachel: fast die ganze Fensterbreite.
$statusPanel.Size = New-Object System.Drawing.Size(920, 125)

# Etwas dunkleres Grün als der Fensterhintergrund, damit sich
# die Kachel abhebt.
$statusPanel.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)

# Dünner Rahmen um die Kachel.
$statusPanel.BorderStyle = "FixedSingle"

# Kachel ins Hauptfenster einhängen.
$hauptForm.Controls.Add($statusPanel)

# --------------------------------------------
# NEU: Score-Kreis (ersetzt die alten Labels "--" / "von 100")
# --------------------------------------------
#
# Ein Panel ist von sich aus leer. Wir zeichnen den Kreis
# selbst hinein - dafür gibt es das Ereignis "Paint".
# Windows ruft diesen Code immer dann auf, wenn das Panel
# neu gezeichnet werden muss.

# Panel als Zeichenfläche für den Kreis.
$scoreKreis = New-Object System.Windows.Forms.Panel

# Position INNERHALB von $statusPanel: 25 von links, 7 von oben
# (gezählt ab der Ecke der Statuskachel).
$scoreKreis.Location = New-Object System.Drawing.Point(25, 7)

# Quadratische Fläche von 110 x 110 Pixeln - der Kreis wird
# später in diese Fläche gezeichnet.
$scoreKreis.Size = New-Object System.Drawing.Size(110, 110)

# Gleiche Hintergrundfarbe wie das Panel darunter,
# damit man den Rand des Kreis-Panels nicht sieht
$scoreKreis.BackColor = $statusPanel.BackColor

# Zeichenfläche in die Statuskachel einhängen (nicht ins
# Fenster) - dadurch liegt sie innerhalb der Kachel.
$statusPanel.Controls.Add($scoreKreis)

# Add_Paint legt fest, was gezeichnet wird, wenn Windows das
# Panel darstellt. Der Block läuft automatisch bei jedem
# Neuzeichnen, z. B. auch wenn das Fenster verdeckt war.
$scoreKreis.Add_Paint({
    # param(...) nimmt die beiden Werte entgegen, die Windows
    # beim Ereignis mitgibt: $sender ist das Panel selbst,
    # $e enthält unter anderem die Zeichenfläche.
    param($sender, $e)

    # $e.Graphics ist das "Zeichenblatt". Alle Zeichenbefehle
    # laufen über dieses Objekt. Kurzer Name, weil es gleich
    # mehrfach gebraucht wird.
    $g = $e.Graphics

    # Kanten weich zeichnen, sonst wirkt der Kreis "treppig"
    # AntiAlias glättet die Übergänge zwischen Farbe und
    # Hintergrund.
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

    # Dicke der Ringlinie in Pixeln
    $dicke = 10

    # Die Linie wird mittig auf den Kreisrand gezeichnet, also
    # ragt sie je zur Hälfte nach aussen. Mit 6 Pixel Abstand
    # zum Panelrand wird nichts abgeschnitten.
    $rand = 6

    # Durchmesser des Kreises: Panelbreite minus dem Abstand
    # auf beiden Seiten (110 - 12 = 98 Pixel).
    $durchmesser = 110 - (2 * $rand)

    # Fläche, auf der Ring und Bogen gezeichnet werden
    # Ein RectangleF ist ein Rechteck mit Kommawerten:
    # x, y, Breite, Höhe. Der Kreis wird in dieses Quadrat
    # eingepasst.
    $kreisFlaeche = New-Object System.Drawing.RectangleF(
        $rand, $rand, $durchmesser, $durchmesser
    )

    # 1) Heller Ring im Hintergrund (immer ein ganzer Kreis)
    # Ein Pen ist der "Stift": Farbe und Linienbreite.
    $stiftHell = New-Object System.Drawing.Pen($ringFarbe, $dicke)

    # DrawEllipse zeichnet die Umrisslinie - in einem Quadrat
    # ergibt das einen vollen Kreis.
    $g.DrawEllipse($stiftHell, $kreisFlaeche)

    # Stift wieder freigeben (belegt Systemressourcen).
    $stiftHell.Dispose()

    # 2) Farbiger Bogen - so lang wie der Score hoch ist
    # Bei 0 Punkten gäbe es keinen Bogen zu zeichnen, darum
    # die Prüfung. -gt heisst "greater than", also grösser als.
    if ($trustscoreAnzeige -gt 0) {

        # 100 Punkte = 360 Grad, also z. B. 75 Punkte = 270 Grad
        # Dreisatz: Punkte durch 100 ergibt den Anteil, mal 360
        # ergibt den Winkel.
        $winkel = 360 * ($trustscoreAnzeige / 100)

        # Zweiter Stift, diesmal in der Score-Farbe von oben
        # (grün, orange oder rot).
        $stiftFarbe = New-Object System.Drawing.Pen($scoreFarbe, $dicke)

        # Abgerundete Enden sehen bei Teil-Bögen schöner aus
        # StartCap ist der Anfang der Linie ...
        $stiftFarbe.StartCap = [System.Drawing.Drawing2D.LineCap]::Round

        # ... EndCap das Ende.
        $stiftFarbe.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

        # -90 Grad bedeutet: Start oben (12 Uhr), danach im Uhrzeigersinn
        # Reihenfolge der Werte: Stift, Fläche, Startwinkel,
        # Länge des Bogens in Grad. 0 Grad wäre rechts (3 Uhr).
        $g.DrawArc($stiftFarbe, $kreisFlaeche, -90, $winkel)

        # Auch diesen Stift wieder freigeben.
        $stiftFarbe.Dispose()
    }

    # 3) Beschriftung in der Mitte des Kreises
    # StringFormat steuert, wie Text innerhalb einer Fläche
    # ausgerichtet wird.
    $ausrichtung = New-Object System.Drawing.StringFormat

    # Waagrechte Ausrichtung: zentriert.
    $ausrichtung.Alignment = [System.Drawing.StringAlignment]::Center

    # Senkrechte Ausrichtung: zentriert.
    $ausrichtung.LineAlignment = [System.Drawing.StringAlignment]::Center

    # Verhindert, dass Text am Rand der Textfläche abgeschnitten wird
    $ausrichtung.FormatFlags = [System.Drawing.StringFormatFlags]::NoClip

    # Kleine Schrift für "Score" und "von 100".
    $schriftKlein = New-Object System.Drawing.Font("Segoe UI", 9)

    # Grosse, fette Schrift für die Zahl in der Mitte.
    $schriftGross = New-Object System.Drawing.Font(
        "Segoe UI", 22, [System.Drawing.FontStyle]::Bold
    )

    # Ein Brush ist die "Füllfarbe" für Text und Flächen -
    # anders als ein Pen, der nur Linien zeichnet.
    # Hier ein gedämpftes Grau-Grün für die kleinen Texte.
    $pinselGrau = New-Object System.Drawing.SolidBrush(
        [System.Drawing.Color]::FromArgb(67, 89, 76)
    )

    # Zweiter Pinsel in der Score-Farbe für die Zahl.
    $pinselFarbe = New-Object System.Drawing.SolidBrush($scoreFarbe)

    # Wort "Score" (oben)
    # DrawString schreibt Text. Reihenfolge der Werte: Text,
    # Schrift, Pinsel, Fläche (hier ab 24 Pixel von oben,
    # 110 breit, 18 hoch) und die Ausrichtung von oben.
    $g.DrawString(
        "Score", $schriftKlein, $pinselGrau,
        (New-Object System.Drawing.RectangleF(0, 24, 110, 18)),
        $ausrichtung
    )

    # Die Zahl (Mitte)
    # [string] wandelt die Zahl in Text um, weil DrawString
    # Text erwartet. Die Fläche liegt in der Kreismitte.
    $g.DrawString(
        [string]$trustscoreAnzeige, $schriftGross, $pinselFarbe,
        (New-Object System.Drawing.RectangleF(0, 33, 110, 44)),
        $ausrichtung
    )

    # "von 100" (unten)
    # Dritte Textzeile, 70 Pixel von oben.
    $g.DrawString(
        "von 100", $schriftKlein, $pinselGrau,
        (New-Object System.Drawing.RectangleF(0, 70, 110, 18)),
        $ausrichtung
    )

    # Zeichenwerkzeuge wieder freigeben
    # Kleine Schrift freigeben.
    $schriftKlein.Dispose()

    # Grosse Schrift freigeben.
    $schriftGross.Dispose()

    # Grauen Pinsel freigeben.
    $pinselGrau.Dispose()

    # Farbigen Pinsel freigeben.
    $pinselFarbe.Dispose()

    # StringFormat freigeben. Wichtig, weil dieser ganze Block
    # bei jedem Neuzeichnen erneut läuft - ohne Dispose würde
    # sich mit der Zeit Speicher ansammeln.
    $ausrichtung.Dispose()
})

# GEÄNDERT: Titel nach rechts gerückt, damit der Kreis Platz hat
# Label für die Überschrift in der Statuskachel.
$statusTitel = New-Object System.Windows.Forms.Label

# Der angezeigte Text.
$statusTitel.Text = "Dein Sicherheitsstatus"

# Position innerhalb der Statuskachel: 165 von links - also
# rechts neben dem Kreis (der endet bei 25 + 110 = 135).
$statusTitel.Location = New-Object System.Drawing.Point(165, 22)

# Grösse des Labels.
$statusTitel.Size = New-Object System.Drawing.Size(730, 42)

# Fette Schrift in 20 Punkt.
$statusTitel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 20, [System.Drawing.FontStyle]::Bold
)

# Schriftfarbe: dunkles Grün.
$statusTitel.ForeColor = [System.Drawing.Color]::FromArgb(23, 59, 45)

# Label in die Statuskachel einhängen.
$statusPanel.Controls.Add($statusTitel)

# GEÄNDERT: Zeigt jetzt das Statuswort in der Score-Farbe
# Label für das Statuswort unter der Überschrift.
$statusText = New-Object System.Windows.Forms.Label

# Hier kommt das Wort aus der if/else-Abfrage von oben rein -
# also "Gut", "Noch nicht optimal" oder "Kritisch".
$statusText.Text = $statusWort

# Position unter dem Titel.
$statusText.Location = New-Object System.Drawing.Point(167, 64)

# Grösse des Labels.
$statusText.Size = New-Object System.Drawing.Size(730, 38)

# Schrift in 16 Punkt, nicht fett.
$statusText.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16
)

# Schriftfarbe ebenfalls aus der if/else-Abfrage - Wort und
# Farbe passen so immer zusammen.
$statusText.ForeColor = $scoreFarbe

# Label in die Statuskachel einhängen.
$statusPanel.Controls.Add($statusText)

# --------------------------------------------
# Sicherheitsfunktion 1 - Platzhalter
# --------------------------------------------

# Panel als Kachel für die erste Sicherheitsfunktion.
$funktion1 = New-Object System.Windows.Forms.Panel

# Position: links unten unter der Statuskachel.
$funktion1.Location = New-Object System.Drawing.Point(30, 270)

# Grösse: 450 x 100 Pixel - zwei solche Kacheln passen
# nebeneinander ins Fenster.
$funktion1.Size = New-Object System.Drawing.Size(450, 100)

# Grüner Hintergrund = Zustand "alles in Ordnung".
$funktion1.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)

# Dünner Rahmen um die Kachel.
$funktion1.BorderStyle = "FixedSingle"

# Kachel ins Hauptfenster einhängen.
$hauptForm.Controls.Add($funktion1)

# Icon Platzhalter
# Label für das Symbol links in der Kachel.
$icon1 = New-Object System.Windows.Forms.Label

# Schild-Symbol als Text.
$icon1.Text = "🛡"

# Position innerhalb der Kachel.
$icon1.Location = New-Object System.Drawing.Point(15, 20)

# Grösse des Symbolfelds.
$icon1.Size = New-Object System.Drawing.Size(65, 60)

# Symbolschrift in 30 Punkt.
$icon1.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)

# Symbol mittig ausrichten.
$icon1.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Symbol-Label in die Kachel einhängen.
$funktion1.Controls.Add($icon1)

# Funktionsname Platzhalter
# Label für den Namen der Funktion.
$funktion1Titel = New-Object System.Windows.Forms.Label

# Platzhaltertext - wird später durch den echten Namen
# ersetzt (z. B. "Windows Defender").
$funktion1Titel.Text = "Funktion 1"

# Position rechts neben dem Symbol.
$funktion1Titel.Location = New-Object System.Drawing.Point(90, 15)

# GEÄNDERT: Breite von 330 auf 195 verkleinert,
# damit rechts Platz für den neuen Einstellungen-Button ist
$funktion1Titel.Size = New-Object System.Drawing.Size(195, 30)

# Fette Schrift in 13 Punkt.
$funktion1Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

# Label in die Kachel einhängen.
$funktion1.Controls.Add($funktion1Titel)

# Status Platzhalter
# Label für die Statuszeile unter dem Namen.
$funktion1Status = New-Object System.Windows.Forms.Label

# Platzhaltertext - später z. B. "Status: Aktiv".
$funktion1Status.Text = "Status: Platzhalter"

# Position unter dem Funktionsnamen.
$funktion1Status.Location = New-Object System.Drawing.Point(90, 50)

# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion1Status.Size = New-Object System.Drawing.Size(195, 30)

# Grüne Schriftfarbe passend zum Zustand "in Ordnung".
# Eine eigene Schrift wird hier nicht gesetzt - es gilt also
# die Standardschrift des Fensters (Segoe UI, 12 Punkt).
$funktion1Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Label in die Kachel einhängen.
$funktion1.Controls.Add($funktion1Status)

# NEU: Einstellungen-Button für Funktion 1
# Nur die Optik - der Button macht beim Klicken noch nichts.
# (Dafür bräuchte es später ein Add_Click({ ... }) wie bei
# den Timern weiter oben.)
$funktion1Button = New-Object System.Windows.Forms.Button

# Beschriftung des Buttons.
$funktion1Button.Text = "Einstellungen"

# Position im Panel: rechts, vertikal mittig (Panel ist 450x100 gross)
$funktion1Button.Location = New-Object System.Drawing.Point(300, 29)

# Grösse des Buttons.
$funktion1Button.Size = New-Object System.Drawing.Size(130, 42)

# Schrift in 11 Punkt, normal.
$funktion1Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)

# Weisser Hintergrund - hebt den Button von der grünen Kachel ab.
$funktion1Button.BackColor = [System.Drawing.Color]::White

# Schrift- und Rahmenfarbe passend zum Status (grün = alles in Ordnung)
$funktion1Button.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# FlatStyle "Flat" entfernt den 3D-Effekt des Standardbuttons.
# Nur so lassen sich BackColor und der Rahmen unten überhaupt
# frei bestimmen.
$funktion1Button.FlatStyle = "Flat"

# Rahmenbreite in Pixeln (0 wäre ganz ohne Rahmen).
$funktion1Button.FlatAppearance.BorderSize = 1

# Rahmenfarbe, gleich wie die Schriftfarbe.
$funktion1Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Button in die Kachel einhängen.
$funktion1.Controls.Add($funktion1Button)

# --------------------------------------------
# Sicherheitsfunktion 2 - Platzhalter
# --------------------------------------------

# Panel als Kachel für die zweite Sicherheitsfunktion.
# Aufbau identisch zu Funktion 1, nur andere Position.
$funktion2 = New-Object System.Windows.Forms.Panel

# Position: rechts neben Kachel 1 (30 + 450 + 20 Abstand = 500),
# auf derselben Höhe.
$funktion2.Location = New-Object System.Drawing.Point(500, 270)

# Gleiche Grösse wie Kachel 1.
$funktion2.Size = New-Object System.Drawing.Size(450, 100)

# Grüner Hintergrund = Zustand "in Ordnung".
$funktion2.BackColor = [System.Drawing.Color]::FromArgb(232, 245, 237)

# Dünner Rahmen.
$funktion2.BorderStyle = "FixedSingle"

# Kachel ins Hauptfenster einhängen.
$hauptForm.Controls.Add($funktion2)

# Icon Platzhalter
# Label für das Symbol in Kachel 2.
$icon2 = New-Object System.Windows.Forms.Label

# Schild-Symbol als Text.
$icon2.Text = "🛡"

# Position innerhalb der Kachel - gleiche Werte wie bei
# Kachel 1, weil die Position ab der Kachelecke zählt.
$icon2.Location = New-Object System.Drawing.Point(15, 20)

# Grösse des Symbolfelds.
$icon2.Size = New-Object System.Drawing.Size(65, 60)

# Symbolschrift in 30 Punkt.
$icon2.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)

# Symbol mittig ausrichten.
$icon2.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Symbol-Label in die Kachel einhängen.
$funktion2.Controls.Add($icon2)

# Funktionsname Platzhalter
# Label für den Namen der zweiten Funktion.
$funktion2Titel = New-Object System.Windows.Forms.Label

# Platzhaltertext.
$funktion2Titel.Text = "Funktion 2"

# Position rechts neben dem Symbol.
$funktion2Titel.Location = New-Object System.Drawing.Point(90, 15)

# GEÄNDERT: Breite von 330 auf 195 verkleinert (Platz für den Button)
$funktion2Titel.Size = New-Object System.Drawing.Size(195, 30)

# Fette Schrift in 13 Punkt.
$funktion2Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

# Label in die Kachel einhängen.
$funktion2.Controls.Add($funktion2Titel)

# Status Platzhalter
# Label für die Statuszeile.
$funktion2Status = New-Object System.Windows.Forms.Label

# Platzhaltertext.
$funktion2Status.Text = "Status: Platzhalter"

# Position unter dem Funktionsnamen.
$funktion2Status.Location = New-Object System.Drawing.Point(90, 50)

# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion2Status.Size = New-Object System.Drawing.Size(195, 30)

# Grüne Schriftfarbe.
$funktion2Status.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Label in die Kachel einhängen.
$funktion2.Controls.Add($funktion2Status)

# NEU: Einstellungen-Button für Funktion 2 (nur Optik, keine Funktion)
$funktion2Button = New-Object System.Windows.Forms.Button

# Beschriftung des Buttons.
$funktion2Button.Text = "Einstellungen"

# Position rechts in der Kachel, senkrecht mittig.
$funktion2Button.Location = New-Object System.Drawing.Point(300, 29)

# Grösse des Buttons.
$funktion2Button.Size = New-Object System.Drawing.Size(130, 42)

# Schrift in 11 Punkt, normal.
$funktion2Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)

# Weisser Hintergrund.
$funktion2Button.BackColor = [System.Drawing.Color]::White

# Grüne Schriftfarbe passend zum Status.
$funktion2Button.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Flaches Design ohne 3D-Effekt.
$funktion2Button.FlatStyle = "Flat"

# Rahmenbreite 1 Pixel.
$funktion2Button.FlatAppearance.BorderSize = 1

# Rahmenfarbe wie die Schriftfarbe.
$funktion2Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Button in die Kachel einhängen.
$funktion2.Controls.Add($funktion2Button)

# --------------------------------------------
# Sicherheitsfunktion 3 - Platzhalter
# --------------------------------------------

# Panel als Kachel für die dritte Sicherheitsfunktion.
$funktion3 = New-Object System.Windows.Forms.Panel

# Position: eine Reihe tiefer (385) und waagrecht zentriert.
# Rechnung: (1000 - 450) / 2 = 275.
$funktion3.Location = New-Object System.Drawing.Point(275, 385)

# Gleiche Grösse wie die anderen Kacheln.
$funktion3.Size = New-Object System.Drawing.Size(450, 100)

# Hier ein heller Orangeton statt Grün - diese Kachel zeigt
# den Zustand "Problem gefunden".
$funktion3.BackColor = [System.Drawing.Color]::FromArgb(255, 243, 229)

# Dünner Rahmen.
$funktion3.BorderStyle = "FixedSingle"

# Kachel ins Hauptfenster einhängen.
$hauptForm.Controls.Add($funktion3)

# Icon Platzhalter
# Label für das Symbol in Kachel 3.
$icon3 = New-Object System.Windows.Forms.Label

# Schild-Symbol als Text.
$icon3.Text = "🛡"

# Position innerhalb der Kachel.
$icon3.Location = New-Object System.Drawing.Point(15, 20)

# Grösse des Symbolfelds.
$icon3.Size = New-Object System.Drawing.Size(65, 60)

# Symbolschrift in 30 Punkt.
$icon3.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 30)

# Symbol mittig ausrichten.
$icon3.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

# Symbol-Label in die Kachel einhängen.
$funktion3.Controls.Add($icon3)

# Funktionsname Platzhalter
# Label für den Namen der dritten Funktion.
$funktion3Titel = New-Object System.Windows.Forms.Label

# Platzhaltertext.
$funktion3Titel.Text = "Funktion 3"

# Position rechts neben dem Symbol.
$funktion3Titel.Location = New-Object System.Drawing.Point(90, 15)

# GEÄNDERT: Breite von 330 auf 195 verkleinert (Platz für den Button)
$funktion3Titel.Size = New-Object System.Drawing.Size(195, 30)

# Fette Schrift in 13 Punkt.
$funktion3Titel.Font = New-Object System.Drawing.Font(
    "Segoe UI", 13, [System.Drawing.FontStyle]::Bold
)

# Label in die Kachel einhängen.
$funktion3.Controls.Add($funktion3Titel)

# Status Platzhalter
# Label für die Statuszeile.
$funktion3Status = New-Object System.Windows.Forms.Label

# Platzhaltertext.
$funktion3Status.Text = "Status: Platzhalter"

# Position unter dem Funktionsnamen.
$funktion3Status.Location = New-Object System.Drawing.Point(90, 50)

# GEÄNDERT: Breite von 330 auf 195 verkleinert (siehe oben)
$funktion3Status.Size = New-Object System.Drawing.Size(195, 30)

# Orange Schriftfarbe statt Grün - dieselbe Farbe wie beim
# mittleren Trustscore-Bereich weiter oben.
$funktion3Status.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

# Label in die Kachel einhängen.
$funktion3.Controls.Add($funktion3Status)

# NEU: Einstellungen-Button für Funktion 3 (nur Optik, keine Funktion)
# Hier in Orange, weil diese Kachel den Zustand "Problem gefunden" zeigt
# - genau so wie auf dem Beispielbild.
$funktion3Button = New-Object System.Windows.Forms.Button

# Beschriftung des Buttons.
$funktion3Button.Text = "Einstellungen"

# Position rechts in der Kachel, senkrecht mittig.
$funktion3Button.Location = New-Object System.Drawing.Point(300, 29)

# Grösse des Buttons.
$funktion3Button.Size = New-Object System.Drawing.Size(130, 42)

# Schrift in 11 Punkt, normal.
$funktion3Button.Font = New-Object System.Drawing.Font(
    "Segoe UI", 11, [System.Drawing.FontStyle]::Regular
)

# Weisser Hintergrund.
$funktion3Button.BackColor = [System.Drawing.Color]::White

# Orange Schriftfarbe passend zum Status dieser Kachel.
$funktion3Button.ForeColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

# Flaches Design ohne 3D-Effekt.
$funktion3Button.FlatStyle = "Flat"

# Rahmenbreite 1 Pixel.
$funktion3Button.FlatAppearance.BorderSize = 1

# Rahmenfarbe wie die Schriftfarbe (orange).
$funktion3Button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(200, 80, 20)

# Button in die Kachel einhängen.
$funktion3.Controls.Add($funktion3Button)

# --------------------------------------------
# Alle empfohlenen Funktionen aktivieren
# --------------------------------------------

# Grosser Hauptbutton am unteren Fensterrand.
$alleAktivieren = New-Object System.Windows.Forms.Button

# Beschriftung des Buttons.
$alleAktivieren.Text = "Alle empfohlenen Funktionen aktivieren"

# Position: 30 von links, 505 von oben.
$alleAktivieren.Location = New-Object System.Drawing.Point(30, 505)

# Grösse: über die ganze Fensterbreite (920) und 55 hoch.
$alleAktivieren.Size = New-Object System.Drawing.Size(920, 55)

# Grosse, fette Schrift (16 Punkt) - dieser Button ist die
# wichtigste Aktion im Fenster.
$alleAktivieren.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16, [System.Drawing.FontStyle]::Bold
)

# Kräftig grüner Hintergrund (gefüllter Button).
$alleAktivieren.BackColor = [System.Drawing.Color]::FromArgb(23, 140, 90)

# Weisse Schrift - guter Kontrast auf dem grünen Grund.
$alleAktivieren.ForeColor = [System.Drawing.Color]::White

# Flaches Design. Auch hier ist noch kein Add_Click gesetzt,
# der Button macht beim Klicken also noch nichts.
$alleAktivieren.FlatStyle = "Flat"

# Button ins Hauptfenster einhängen.
$hauptForm.Controls.Add($alleAktivieren)

# --------------------------------------------
# Erneut überprüfen
# --------------------------------------------

# Zweiter grosser Button, direkt unter dem ersten.
$erneutPruefen = New-Object System.Windows.Forms.Button

# Beschriftung des Buttons.
$erneutPruefen.Text = "Erneut überprüfen"

# Position: 570 von oben (505 + 55 Höhe + 10 Abstand).
$erneutPruefen.Location = New-Object System.Drawing.Point(30, 570)

# Gleiche Grösse wie der Button darüber.
$erneutPruefen.Size = New-Object System.Drawing.Size(920, 55)

# Gleiche Schrift wie der Button darüber.
$erneutPruefen.Font = New-Object System.Drawing.Font(
    "Segoe UI", 16, [System.Drawing.FontStyle]::Bold
)

# Weisser Hintergrund - dadurch wirkt dieser Button als
# zweite, weniger wichtige Aktion.
$erneutPruefen.BackColor = [System.Drawing.Color]::White

# Dunkelgrüne Schrift.
$erneutPruefen.ForeColor = [System.Drawing.Color]::FromArgb(23, 115, 75)

# Flaches Design.
$erneutPruefen.FlatStyle = "Flat"

# Button ins Hauptfenster einhängen.
$hauptForm.Controls.Add($erneutPruefen)

# --------------------------------------------
# Hinweis unten
# --------------------------------------------

# Label für den Hinweis am Fensterrand.
$hinweis = New-Object System.Windows.Forms.Label

# Der Hinweistext. Das ⓘ am Anfang ist ein Info-Symbol
# direkt im Text - es braucht also kein eigenes Bild.
$hinweis.Text = "ⓘ Beispielansicht – die angezeigten Sicherheitswerte sind noch keine echten Prüfergebnisse."

# Position ganz unten im Fenster.
$hinweis.Location = New-Object System.Drawing.Point(35, 640)

# Grösse des Labels.
$hinweis.Size = New-Object System.Drawing.Size(920, 30)

# Kleine Schrift in 10 Punkt.
$hinweis.Font = New-Object System.Drawing.Font(
    "Segoe UI", 10
)

# Graue Schriftfarbe - der Hinweis soll da sein, aber nicht
# vom Inhalt ablenken.
$hinweis.ForeColor = [System.Drawing.Color]::FromArgb(100, 120, 130)

# Label ins Hauptfenster einhängen.
$hauptForm.Controls.Add($hinweis)

# --------------------------------------------
# Hauptfenster anzeigen
# --------------------------------------------

# Hauptfenster anzeigen und das Skript hier anhalten, bis das
# Fenster geschlossen wird. [void] unterdrückt wieder den
# Rückgabewert. Danach ist das Skript zu Ende.
[void]$hauptForm.ShowDialog()
