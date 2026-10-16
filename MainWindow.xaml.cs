using System.Windows;

namespace SecureCheck;

public partial class MainWindow : Window
{
    public MainWindow()
    {
        InitializeComponent();
    }

    private void Scan_Click(object sender, RoutedEventArgs e)
    {
        StatusText.Text = "Scan-Funktion noch nicht verbunden";
        ScoreText.Text = "Noch kein Trust Score verfügbar. Als Nächstes verbinden wir echte, nur lesende Windows-Sicherheitschecks.";
        FeedbackText.Text = "Der Button funktioniert. Die eigentlichen Prüfungen werden im nächsten Entwicklungsschritt ergänzt.";
        FeedbackText.Foreground = System.Windows.Media.Brushes.LightSkyBlue;
    }

    private void Overview_Click(object sender, RoutedEventArgs e)
    {
        FeedbackText.Text = "Du bist bereits auf der Übersicht.";
        FeedbackText.Foreground = System.Windows.Media.Brushes.LightSkyBlue;
    }

    private void Checks_Click(object sender, RoutedEventArgs e)
    {
        MessageBox.Show(
            "Hier kommen als Nächstes die einzelnen Sicherheitschecks für Defender, Firewall und Updates hin.",
            "Sicherheitschecks – geplant",
            MessageBoxButton.OK,
            MessageBoxImage.Information);
    }

    private void Settings_Click(object sender, RoutedEventArgs e)
    {
        MessageBox.Show(
            "Einstellungen und Änderungen an Windows-Schutzfunktionen werden später ergänzt. Änderungen sollen nur nach klarer Bestätigung erfolgen.",
            "Einstellungen – geplant",
            MessageBoxButton.OK,
            MessageBoxImage.Information);
    }
}
