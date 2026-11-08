# Trustscore.ps1

# WPF braucht STA
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
    return
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# ============================================================
# Trustscore berechnen
# Rohpunkte: Virenschutz 15 + Firewall 15 + Updates 10 = 40
# Anzeige:   auf 100 umgerechnet (15 = 37.5 %, 10 = 25 %)
# Ein Check, der nicht ausgefuehrt werden kann, zaehlt als 0 Punkte
# (er faellt NICHT aus der Wertung).
# ============================================================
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
$Trustscore = [int][Math]::Round($Score / $MaxScore * 100, [MidpointRounding]::AwayFromZero)

if ($Trustscore -ge 90)     { $Status = 'Gut';                $Color = '#7AC943' }
elseif ($Trustscore -ge 70) { $Status = 'Noch nicht optimal'; $Color = '#F5A623' }
else                        { $Status = 'Kritisch';           $Color = '#E53935' }

# ============================================================
# Anzeige wie auf dem Bild
# ============================================================
[xml]$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Secure Check" Width="900" Height="300" ResizeMode="NoResize"
        WindowStartupLocation="CenterScreen" Background="White" FontFamily="Segoe UI">
  <DockPanel>

    <!-- Logo / Secure Check -->
    <Border DockPanel.Dock="Top" BorderBrush="#707070" BorderThickness="0,0,0,1" Padding="16,8">
      <StackPanel Orientation="Horizontal">
        <Viewbox Width="24" Height="24">
          <Canvas Width="24" Height="24">
            <Path Fill="#2563EB" Data="M12,2 L4,5 V11 C4,16 7.5,20.5 12,22 C16.5,20.5 20,16 20,11 V5 Z"/>
            <Path Stroke="White" StrokeThickness="2" Data="M8.5,12 L11,14.5 L15.5,9.5"/>
          </Canvas>
        </Viewbox>
        <TextBlock Text="Secure Check" FontSize="16" FontWeight="SemiBold" Margin="8,0,0,0" VerticalAlignment="Center"/>
      </StackPanel>
    </Border>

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
