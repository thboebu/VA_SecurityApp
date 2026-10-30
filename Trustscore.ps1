```powershell
# Trustscore.ps1

# WPF braucht STA
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
    return
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# ============================================================
# Trustscore berechnen
# ============================================================
$Score    = 0
$MaxScore = 0

# 1) Virenschutz aktiv (15)
try {
    $mp = Get-MpComputerStatus -ErrorAction Stop
    $MaxScore += 15
    if ($mp.AntivirusEnabled -and $mp.RealTimeProtectionEnabled) { $Score += 15 }
} catch { }

# 2) Virensignaturen aktuell (10)
try {
    $mp = Get-MpComputerStatus -ErrorAction Stop
    $MaxScore += 10
    if ($mp.AntivirusSignatureAge -le 3) { $Score += 10 }
} catch { }

# 3) Firewall aktiv (15)
try {
    $fw = Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop
    $MaxScore += 15
    if (-not ($fw | Where-Object { "$($_.Enabled)" -ne 'True' })) { $Score += 15 }
} catch { }

# 4) Windows-Updates (10)
try {
    $last = Get-HotFix -ErrorAction Stop | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1
    $MaxScore += 10
    if ($last -and ((Get-Date) - $last.InstalledOn).Days -le 45) { $Score += 10 }
} catch { }

# 5) BitLocker (15)
try {
    $bl = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction Stop
    $MaxScore += 15
    if ("$($bl.ProtectionStatus)" -eq 'On') { $Score += 15 }
} catch { }

# 6) UAC (10)
try {
    $uac = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -ErrorAction Stop
    $MaxScore += 10
    if ($uac.EnableLUA -eq 1 -and $uac.ConsentPromptBehaviorAdmin -ne 0) { $Score += 10 }
} catch { }

# 7) Secure Boot (5)
$MaxScore += 5
try {
    $sb = Get-ItemPropertyValue 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State' -Name UEFISecureBootEnabled -ErrorAction Stop
    if ($sb -eq 1) { $Score += 5 }
} catch { }

# 8) TPM (5)
try {
    $tpm = Get-Tpm -ErrorAction Stop
    $MaxScore += 5
    if ($tpm.TpmPresent -and $tpm.TpmReady) { $Score += 5 }
} catch { }

# 9) Gastkonto deaktiviert (5)
try {
    $guest = Get-CimInstance Win32_UserAccount -Filter "LocalAccount=True AND SID LIKE 'S-1-5-%-501'" -ErrorAction Stop | Select-Object -First 1
    $MaxScore += 5
    if (-not $guest -or $guest.Disabled) { $Score += 5 }
} catch { }

# 10) SMBv1 deaktiviert (5)
try {
    $smb = Get-SmbServerConfiguration -ErrorAction Stop
    $MaxScore += 5
    if (-not $smb.EnableSMB1Protocol) { $Score += 5 }
} catch { }

# 11) Remotedesktop abgesichert (5)
try {
    $ts  = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -ErrorAction Stop
    $nla = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -ErrorAction Stop).UserAuthentication
    $MaxScore += 5
    if ($ts.fDenyTSConnections -eq 1 -or $nla -eq 1) { $Score += 5 }
} catch { }

if ($MaxScore -gt 0) { $Trustscore = [int][Math]::Round($Score / $MaxScore * 100) } else { $Trustscore = 0 }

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
```
