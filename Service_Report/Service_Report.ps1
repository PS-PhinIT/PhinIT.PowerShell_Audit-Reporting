#Requires -Version 5.1
<#
.SYNOPSIS
    Service_Report (easyServiceReport) - Windows Services Security Reporting Tool mit WPF GUI

.DESCRIPTION
    GUI-Tool, das alle Windows-Dienste mit ihrem Dienstkonto anzeigt und
    sicherheitskritische Konten (LocalSystem, Administrator-Konten) hervorhebt.
    Benutzerdefinierte Dienstkonten (gespeichertes Passwort) werden als Warnung,
    eingeschränkte Built-in-/virtuelle Konten als Normal eingestuft.
    Der Bericht kann als HTML exportiert werden.

.NOTES
    Version: 0.0.5
    Autor:   PhinIT
    Datum:   2026-12-30

.EXAMPLE
    .\Service_Report.ps1
#>

Set-StrictMode -Off
$ErrorActionPreference = "Continue"

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# ===========================
# CONFIGURATION
# ===========================

$script:ToolVersion = '0.0.5'

# Hochprivilegierte Konten (Regex, case-insensitive)
$script:CriticalAccountPatterns = @(
    '^(\.\\)?localsystem$',
    '^(nt authority\\)?system$'
)

# Kontoname (ohne Domäne) deutet auf ein Administratorkonto hin; wird erst nach den eingeschränkten Konten geprüft
$script:AdminAccountPattern = 'admin'

# Eingeschränkte Built-in-/virtuelle Konten und gMSA (Regex, case-insensitive)
$script:LowPrivilegeAccountPatterns = @(
    '^nt authority\\local ?service$',
    '^nt authority\\network ?service$',
    '^(nt authority\\)?local ?service$',
    '^(nt authority\\)?network ?service$',
    '^nt service\\',
    '^nt virtual machine\\',
    '\$$'
)

$script:CurrentServices = @()

# ===========================
# FUNCTIONS
# ===========================

function Get-ServiceAccountInfo {
    try {
        $services = @(Get-CimInstance -ClassName Win32_Service -Property Name, DisplayName, State, StartMode, StartName, ProcessId, PathName -ErrorAction Stop |
            ForEach-Object {
                $risk = Get-AccountRiskLevel -Account $_.StartName
                $note = ''
                if (Test-UnquotedServicePath -PathName $_.PathName) {
                    $note = 'Dienstpfad ohne Anführungszeichen'
                    if ($risk -in @('Normal', 'Unknown')) { $risk = 'Warning' }
                }
                [PSCustomObject]@{
                    'Name'           = $_.Name
                    'DisplayName'    = $_.DisplayName
                    'State'          = $_.State
                    'StartMode'      = $_.StartMode
                    'ServiceAccount' = $_.StartName
                    'ProcessID'      = $_.ProcessId
                    'PathName'       = $_.PathName
                    'RiskLevel'      = $risk
                    'Note'           = $note
                }
            })
        return $services
    }
    catch {
        [System.Windows.MessageBox]::Show("Fehler beim Abrufen der Services: $($_.Exception.Message)", "Fehler", "OK", "Error") | Out-Null
        return $null
    }
}

# Dienstpfad mit Leerzeichen, aber ohne Anführungszeichen: ermöglicht Rechteausweitung über C:\Program.exe usw.
function Test-UnquotedServicePath {
    param([AllowNull()][string]$PathName)
    if ([string]::IsNullOrWhiteSpace($PathName) -or $PathName -match '^\s*"') { return $false }
    return ($PathName -match '^\s*(.+?\.exe)(\s|$)' -and $Matches[1] -match '\s')
}

function Get-AccountRiskLevel {
    param([string]$Account)

    if ([string]::IsNullOrWhiteSpace($Account)) { return 'Unknown' }

    $accountName = $Account.Trim()

    foreach ($pattern in $script:CriticalAccountPatterns) {
        if ($accountName -match $pattern) { return 'Critical' }
    }

    foreach ($pattern in $script:LowPrivilegeAccountPatterns) {
        if ($accountName -match $pattern) { return 'Normal' }
    }

    # Nur den Kontonamen prüfen, nicht die Domäne (z. B. CORP-ADMIN\svc_backup)
    if (($accountName -split '\\')[-1] -match $script:AdminAccountPattern) { return 'Critical' }

    # Benutzerdefiniertes Konto (Passwort wird im Dienst-Manager gespeichert)
    return 'Warning'
}

function Get-RiskSortOrder {
    param([string]$RiskLevel)
    switch ($RiskLevel) {
        'Critical' { 0 }
        'Warning'  { 1 }
        'Normal'   { 2 }
        default    { 3 }
    }
}

function Get-RiskStatistic {
    param([object[]]$Services)

    $stats = @{ 'Critical' = 0; 'Warning' = 0; 'Normal' = 0; 'Unknown' = 0 }
    foreach ($service in $Services) {
        $stats[$service.RiskLevel]++
    }
    return $stats
}

function ConvertTo-HtmlText {
    param([AllowNull()][object]$Value)
    if ($null -eq $Value) { return '' }
    return [System.Net.WebUtility]::HtmlEncode([string]$Value)
}

# Gestaltung der HTML-Berichte: linksbündig über die volle Breite, breite Tabellen wachsen nach rechts (in allen Tools gleich)
$script:ReportCss = @'
  * { box-sizing: border-box; }

  body {
    width: max-content;
    min-width: 100%;
    margin: 0;
    background: #F3F5F8;
    color: #1F2933;
    font-family: 'Segoe UI', Arial, sans-serif;
    font-size: 10pt;
    line-height: 1.45;
    text-align: left;
  }

  header {
    padding: 20px 24px;
    background: #0B3A66;
    color: #FFFFFF;
  }

  /* Kopf und Fuß bleiben beim seitlichen Scrollen breiter Tabellen links stehen */
  header > div, footer > div {
    position: sticky;
    left: 24px;
    width: fit-content;
    max-width: calc(100vw - 64px);
  }

  .product { color: #B9D6F2; font-size: 9pt; }
  h1 { margin: 2px 0 14px 0; font-size: 19pt; font-weight: 600; line-height: 1.2; }

  .facts { display: flex; flex-wrap: wrap; gap: 8px 32px; margin: 0; }
  .facts dt { color: #B9D6F2; font-size: 8.5pt; }
  .facts dd { margin: 0; font-size: 11pt; font-weight: 600; }

  main { padding: 20px 24px; }

  table {
    width: 100%;
    border-collapse: separate;
    border-spacing: 0;
    background: #FFFFFF;
    border: 1px solid #D5DBE3;
  }

  th, td {
    max-width: 420px;
    padding: 7px 12px;
    border-bottom: 1px solid #E4E8EE;
    font-size: 9pt;
    text-align: left;
    vertical-align: top;
    overflow-wrap: break-word;
  }

  td { white-space: pre-wrap; font-variant-numeric: tabular-nums; }

  th {
    position: sticky;
    top: 0;
    background: #DCE8F4;
    color: #0B3A66;
    border-bottom: 2px solid #0B3A66;
    font-weight: 600;
    white-space: nowrap;
  }

  tbody tr:nth-child(even) { background: #F7F9FB; }
  tbody tr:hover { background: #E8F1FA; }
  tbody tr:last-child td { border-bottom: 0; }

  .tag {
    display: inline-block;
    padding: 1px 8px;
    border-radius: 3px;
    font-weight: 600;
    white-space: nowrap;
  }
  .critical { background: #B42318; color: #FFFFFF; }
  .high     { background: #FCD9C8; color: #7A2A0B; }
  .medium   { background: #FFEBB0; color: #614700; }
  .low      { background: #DCEBFA; color: #0B4A80; }
  .ok       { background: #D5F0DD; color: #14562B; }
  .neutral  { background: #E4E8EE; color: #3E4C59; }

  h2 { margin: 24px 0 8px 0; color: #0B3A66; font-size: 13pt; font-weight: 600; }
  main > h2:first-child { margin-top: 0; }
  .note {
    position: sticky;
    left: 24px;
    width: fit-content;
    max-width: min(110ch, calc(100vw - 64px));
    margin: 0 0 16px 0;
    padding: 10px 14px;
    background: #FFFFFF;
    border: 1px solid #D5DBE3;
  }

  a { color: #0B5CAD; }
  footer { padding: 0 24px 20px 24px; color: #52606D; font-size: 8.5pt; }

  @media print {
    @page { size: A4 landscape; margin: 1cm; }
    * { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    body { width: 100%; background: #FFFFFF; }
    header { padding: 12px 16px; }
    main { padding: 12px 0; }
    footer { padding: 0; }
    header > div, footer > div, .note, th { position: static; max-width: none; }
    thead { display: table-header-group; }
    tr { page-break-inside: avoid; }
    th, td { max-width: none; padding: 3px 5px; font-size: 7pt; overflow-wrap: anywhere; }
    th { white-space: normal; overflow-wrap: normal; }
  }
'@

function Export-HTMLReport {
    param([object[]]$Services, [string]$Path)

    $stats = Get-RiskStatistic -Services $Services
    $computer = ConvertTo-HtmlText $env:COMPUTERNAME
    $user = ConvertTo-HtmlText $env:USERNAME

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append(@"
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Windows Services Security Report</title>
<style>
$($script:ReportCss)
</style>
</head>
<body>
<header><div>
    <div class="product">Service_Report</div>
    <h1>Windows Services Security Report</h1>
    <dl class="facts">
        <div><dt>System</dt><dd>$computer</dd></div>
        <div><dt>Benutzer</dt><dd>$user</dd></div>
        <div><dt>Dienste</dt><dd>$(@($Services).Count)</dd></div>
        <div><dt>Kritisch</dt><dd>$($stats['Critical'])</dd></div>
        <div><dt>Warnung</dt><dd>$($stats['Warning'])</dd></div>
        <div><dt>Normal</dt><dd>$($stats['Normal'])</dd></div>
        <div><dt>Unbekannt</dt><dd>$($stats['Unknown'])</dd></div>
        <div><dt>Erstellt am</dt><dd>$(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')</dd></div>
    </dl>
</div></header>
<main>
        <div class="note">
            Dieser Report zeigt alle installierten Services und hebt kritische Konten hervor.
            Kritisch = LocalSystem/Administrator-Konten, Warnung = benutzerdefinierte Dienstkonten oder Dienstpfade ohne Anführungszeichen, Normal = eingeschränkte Built-in-/virtuelle Konten.
        </div>
        <table>
            <thead>
                <tr>
                    <th>Service Name</th>
                    <th>Anzeigename</th>
                    <th>Status</th>
                    <th>Starttyp</th>
                    <th>Konto</th>
                    <th>Pfad</th>
                    <th>Risiko</th>
                    <th>Hinweis</th>
                </tr>
            </thead>
            <tbody>

"@)

    foreach ($service in ($Services | Sort-Object { Get-RiskSortOrder $_.RiskLevel }, Name)) {
        $tag = switch ($service.RiskLevel) { 'Critical' { 'critical' } 'Warning' { 'medium' } 'Normal' { 'ok' } default { 'neutral' } }
        [void]$sb.Append(@"
                <tr>
                    <td>$(ConvertTo-HtmlText $service.Name)</td>
                    <td>$(ConvertTo-HtmlText $service.DisplayName)</td>
                    <td>$(ConvertTo-HtmlText $service.State)</td>
                    <td>$(ConvertTo-HtmlText $service.StartMode)</td>
                    <td>$(ConvertTo-HtmlText $service.ServiceAccount)</td>
                    <td>$(ConvertTo-HtmlText $service.PathName)</td>
                    <td><span class="tag $tag">$(ConvertTo-HtmlText $service.RiskLevel)</span></td>
                    <td>$(ConvertTo-HtmlText $service.Note)</td>
                </tr>

"@)
    }

    [void]$sb.Append(@"
            </tbody>
        </table>
</main>
<footer><div>Bericht erstellt mit Service_Report V$($script:ToolVersion)</div></footer>
</body>
</html>
"@)

    try {
        $sb.ToString() | Out-File -FilePath $Path -Encoding UTF8 -Force -ErrorAction Stop
        [System.Windows.MessageBox]::Show("Report erfolgreich exportiert:`n$Path", "Erfolg", "OK", "Information") | Out-Null
    }
    catch {
        [System.Windows.MessageBox]::Show("Fehler beim Export: $($_.Exception.Message)", "Fehler", "OK", "Error") | Out-Null
    }
}

# ===========================
# WPF GUI
# ===========================

$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Service_Report V$($script:ToolVersion) - Windows Services Security"
        WindowStartupLocation="CenterScreen"
        Width="1400" Height="900"
        Background="#F5F5F5">
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- Header -->
        <Border Grid.Row="0" Background="#007bff" Padding="20">
            <StackPanel>
                <TextBlock Text="Service_Report - easyServiceReport" FontSize="24" FontWeight="Bold" Foreground="White"/>
                <TextBlock Text="Windows Services Security Analysis Tool" FontSize="12" Foreground="#E0E0E0" Margin="0,5,0,0"/>
            </StackPanel>
        </Border>

        <!-- Info Bar -->
        <Border Grid.Row="1" Background="#E7F3FF" BorderThickness="0,0,0,2" BorderBrush="#007bff" Padding="20">
            <StackPanel>
                <TextBlock x:Name="StatusText" Text="Status: Lädt Services..." FontSize="12" Foreground="#0066CC"/>
                <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
                    <TextBlock Text="Kritisch: " FontWeight="Bold" Foreground="#DC3545"/>
                    <TextBlock x:Name="CriticalCount" Text="0" Foreground="#DC3545" Margin="5,0,20,0"/>
                    <TextBlock Text="Warnung: " FontWeight="Bold" Foreground="#B8860B"/>
                    <TextBlock x:Name="WarningCount" Text="0" Foreground="#B8860B" Margin="5,0,20,0"/>
                    <TextBlock Text="Normal: " FontWeight="Bold" Foreground="#28A745"/>
                    <TextBlock x:Name="NormalCount" Text="0" Foreground="#28A745" Margin="5,0,20,0"/>
                    <TextBlock Text="Unbekannt: " FontWeight="Bold" Foreground="#6C757D"/>
                    <TextBlock x:Name="UnknownCount" Text="0" Foreground="#6C757D"/>
                </StackPanel>
            </StackPanel>
        </Border>

        <!-- Data Grid -->
        <DataGrid Grid.Row="2" x:Name="ServiceGrid" AutoGenerateColumns="False" CanUserAddRows="False" IsReadOnly="True"
                  SelectionMode="Single" Background="White" GridLinesVisibility="Horizontal" BorderThickness="0" Margin="0"
                  EnableRowVirtualization="True">
            <DataGrid.Columns>
                <DataGridTextColumn Header="Service Name" Binding="{Binding Name}" Width="200"/>
                <DataGridTextColumn Header="Anzeigename" Binding="{Binding DisplayName}" Width="250"/>
                <DataGridTextColumn Header="Status" Binding="{Binding State}" Width="80"/>
                <DataGridTextColumn Header="Starttyp" Binding="{Binding StartMode}" Width="100"/>
                <DataGridTextColumn Header="Konto" Binding="{Binding ServiceAccount}" Width="250"/>
                <DataGridTextColumn Header="Risiko" Binding="{Binding RiskLevel}" Width="100"/>
                <DataGridTextColumn Header="Hinweis" Binding="{Binding Note}" Width="220"/>
                <DataGridTextColumn Header="Pfad" Binding="{Binding PathName}" Width="400"/>
            </DataGrid.Columns>
            <DataGrid.RowStyle>
                <Style TargetType="DataGridRow">
                    <Setter Property="Background" Value="White"/>
                    <Style.Triggers>
                        <DataTrigger Binding="{Binding RiskLevel}" Value="Critical">
                            <Setter Property="Background" Value="#FFE6E6"/>
                            <Setter Property="FontWeight" Value="Bold"/>
                        </DataTrigger>
                        <DataTrigger Binding="{Binding RiskLevel}" Value="Warning">
                            <Setter Property="Background" Value="#FFF3CD"/>
                        </DataTrigger>
                    </Style.Triggers>
                </Style>
            </DataGrid.RowStyle>
        </DataGrid>

        <!-- Footer -->
        <Border Grid.Row="3" Background="White" Padding="20" BorderThickness="0,1,0,0" BorderBrush="#DDD">
            <DockPanel LastChildFill="False">
                <Button x:Name="RefreshBtn" DockPanel.Dock="Left" Content="🔄 Aktualisieren" Padding="15,10" Margin="0,0,10,0"
                        Background="#007bff" Foreground="White" FontWeight="Bold" Cursor="Hand"
                        ToolTip="Services neu laden"/>
                <Button x:Name="ExportBtn" DockPanel.Dock="Left" Content="💾 Exportieren als HTML" Padding="15,10" Margin="0,0,10,0"
                        Background="#28A745" Foreground="White" FontWeight="Bold" Cursor="Hand"
                        ToolTip="Report als HTML exportieren"/>
                <Button x:Name="CopyBtn" DockPanel.Dock="Left" Content="📋 In Zwischenablage kopieren" Padding="15,10" Margin="0,0,10,0"
                        Background="#17A2B8" Foreground="White" FontWeight="Bold" Cursor="Hand"
                        ToolTip="Ausgewählte Zeile kopieren"/>
                <Button x:Name="CloseBtn" DockPanel.Dock="Right" Content="❌ Beenden" Padding="15,10"
                        Background="#6C757D" Foreground="White" FontWeight="Bold" Cursor="Hand"/>
            </DockPanel>
        </Border>
    </Grid>
</Window>
"@

# Create Window
$reader = [System.Xml.XmlNodeReader]::new([xml]$xaml)
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Get Controls
$ServiceGrid = $window.FindName("ServiceGrid")
$StatusText = $window.FindName("StatusText")
$CriticalCount = $window.FindName("CriticalCount")
$WarningCount = $window.FindName("WarningCount")
$NormalCount = $window.FindName("NormalCount")
$UnknownCount = $window.FindName("UnknownCount")
$RefreshBtn = $window.FindName("RefreshBtn")
$ExportBtn = $window.FindName("ExportBtn")
$CopyBtn = $window.FindName("CopyBtn")
$CloseBtn = $window.FindName("CloseBtn")

# Function to load services (MUST be here, after GUI is loaded)
function Show-ServiceList {
    try {
        $StatusText.Text = "Status: Lädt Services..."
        $ServiceGrid.ItemsSource = $null
        # UI aktualisieren, bevor die (blockierende) Abfrage startet
        $window.Dispatcher.Invoke([action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

        $services = Get-ServiceAccountInfo
        if ($null -eq $services) {
            $StatusText.Text = "Status: ❌ Fehler beim Laden der Services"
            return
        }

        $sorted = @($services | Sort-Object { Get-RiskSortOrder $_.RiskLevel }, Name)
        $script:CurrentServices = $sorted
        $ServiceGrid.ItemsSource = $sorted

        $stats = Get-RiskStatistic -Services $sorted
        $CriticalCount.Text = [string]$stats['Critical']
        $WarningCount.Text = [string]$stats['Warning']
        $NormalCount.Text = [string]$stats['Normal']
        $UnknownCount.Text = [string]$stats['Unknown']

        $StatusText.Text = "Status: ✓ Services geladen ($($sorted.Count) Services gefunden)"
    }
    catch {
        [System.Windows.MessageBox]::Show("Fehler: $($_.Exception.Message)", "Fehler", "OK", "Error") | Out-Null
        $StatusText.Text = "Status: ❌ Fehler"
    }
}

# Button Events
$RefreshBtn.Add_Click({
    Show-ServiceList
})

$ExportBtn.Add_Click({
    if (@($script:CurrentServices).Count -eq 0) {
        [System.Windows.MessageBox]::Show("Keine Daten zum Exportieren vorhanden.", "Hinweis", "OK", "Warning") | Out-Null
        return
    }

    $dialog = New-Object Microsoft.Win32.SaveFileDialog
    $dialog.Filter = "HTML Files (*.html)|*.html|All Files (*.*)|*.*"
    $dialog.FileName = "ServiceReport_$($env:COMPUTERNAME)_$(Get-Date -Format 'yyyyMMdd_HHmmss').html"
    $dialog.InitialDirectory = [Environment]::GetFolderPath('MyDocuments')

    if ($dialog.ShowDialog($window) -eq $true) {
        Export-HTMLReport -Services $script:CurrentServices -Path $dialog.FileName
    }
})

$CopyBtn.Add_Click({
    if ($ServiceGrid.SelectedItem) {
        $item = $ServiceGrid.SelectedItem
        $text = "$($item.Name) | $($item.DisplayName) | $($item.State) | $($item.StartMode) | $($item.ServiceAccount) | $($item.RiskLevel) | $($item.Note) | $($item.PathName)"
        # Die Zwischenablage kann kurzzeitig durch andere Programme gesperrt sein (z. B. RDP-Sitzungen)
        try {
            [System.Windows.Clipboard]::SetDataObject($text, $true)
            [System.Windows.MessageBox]::Show("✓ In Zwischenablage kopiert!", "Erfolg", "OK", "Information") | Out-Null
        }
        catch {
            [System.Windows.MessageBox]::Show("Die Zwischenablage ist gerade gesperrt. Bitte erneut versuchen.`n$($_.Exception.Message)", "Fehler", "OK", "Error") | Out-Null
        }
    } else {
        [System.Windows.MessageBox]::Show("Bitte wählen Sie eine Zeile aus!", "Hinweis", "OK", "Warning") | Out-Null
    }
})

$CloseBtn.Add_Click({
    $window.Close()
})

# Load services after the window has been rendered
$window.Add_ContentRendered({
    Show-ServiceList
})

# Show window
$window.ShowDialog() | Out-Null
