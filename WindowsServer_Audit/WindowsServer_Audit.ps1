<#
================================================================================
    WindowsServer_Audit - Windows Server Audit Tool
    Version: 0.6.2
    
    Beschreibung:
    Umfassendes Server-Audit-Tool mit moderner WPF-GUI.
    Bietet detaillierte Analysen von Systemkonfiguration, Sicherheit, Diensten,
    Rollen und Replikation mit Export-Funktionen (CSV, HTML).
    
    Design: einheitliche PhinIT-Oberfläche (Vorlage ActiveDirectory_Audit) – dunkle Kopf-/Fußzeile,
            Sidebar mit Audit-Kategorien (links), Ergebnis-Karte (rechts)
    
================================================================================
#>

# Name, Version und Stand zentral – werden in Fenstertitel, Kopf-/Fußzeile, Info-Dialog und HTML-Report verwendet
$script:AppName    = 'WindowsServer_Audit'
$script:AppVersion = '0.6.2'
$script:AppDate    = '30.12.2026'

[xml]$Global:XAML = @"
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    xmlns:d="http://schemas.microsoft.com/expression/blend/2008"
    xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"
    Title="$($script:AppName) v$($script:AppVersion)"
    Width="1850"
    Height="1000"
    Background="#F8FAFC"
    FontFamily="Segoe UI"
    ResizeMode="CanResizeWithGrip"
    WindowStartupLocation="CenterScreen">

    <!--  Window Resources for Modern Styling  -->
    <Window.Resources>
        <!--  Modern Card Style  -->
        <Style x:Key="ModernCard" TargetType="Border">
            <Setter Property="Background" Value="White" />
            <Setter Property="CornerRadius" Value="6" />
            <Setter Property="BorderThickness" Value="1" />
            <Setter Property="BorderBrush" Value="#E5E7EB" />
        </Style>

        <!--  Primary Button Style  -->
        <Style x:Key="PrimaryButton" TargetType="Button">
            <Setter Property="Background" Value="#6366F1" />
            <Setter Property="Foreground" Value="White" />
            <Setter Property="BorderThickness" Value="0" />
            <Setter Property="Padding" Value="24,14" />
            <Setter Property="FontWeight" Value="SemiBold" />
            <Setter Property="FontSize" Value="14" />
            <Setter Property="Cursor" Value="Hand" />
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border
                            x:Name="border"
                            Background="{TemplateBinding Background}"
                            CornerRadius="4">
                            <ContentPresenter
                                Margin="{TemplateBinding Padding}"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center" />
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#5B5BD6" />
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#4F46E5" />
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!--  Modern Button Style  -->
        <Style x:Key="ModernButton" TargetType="Button">
            <Setter Property="Background" Value="White" />
            <Setter Property="BorderThickness" Value="1" />
            <Setter Property="BorderBrush" Value="#D1D5DB" />
            <Setter Property="Padding" Value="16,10" />
            <Setter Property="FontWeight" Value="Medium" />
            <Setter Property="FontSize" Value="13" />
            <Setter Property="Cursor" Value="Hand" />
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border
                            x:Name="border"
                            Background="{TemplateBinding Background}"
                            BorderBrush="{TemplateBinding BorderBrush}"
                            BorderThickness="{TemplateBinding BorderThickness}"
                            CornerRadius="4">
                            <ContentPresenter
                                Margin="{TemplateBinding Padding}"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center" />
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#F3F4F6" />
                                <Setter TargetName="border" Property="BorderBrush" Value="#6366F1" />
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#E5E7EB" />
                                <Setter TargetName="border" Property="BorderBrush" Value="#4F46E5" />
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.5" />
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!--  Category Header Style  -->
        <Style x:Key="CategoryHeader" TargetType="TextBlock">
            <Setter Property="FontSize" Value="14" />
            <Setter Property="FontWeight" Value="SemiBold" />
            <Setter Property="Foreground" Value="#1F2937" />
            <Setter Property="Margin" Value="0,8,0,4" />
        </Style>

        <!--  Sidebar Menu Button Style  -->
        <Style x:Key="SidebarButton" TargetType="Button">
            <Setter Property="Background" Value="Transparent" />
            <Setter Property="BorderThickness" Value="0" />
            <Setter Property="Padding" Value="12,8" />
            <Setter Property="FontWeight" Value="Normal" />
            <Setter Property="FontSize" Value="13" />
            <Setter Property="Cursor" Value="Hand" />
            <Setter Property="HorizontalAlignment" Value="Stretch" />
            <Setter Property="HorizontalContentAlignment" Value="Left" />
            <Setter Property="Margin" Value="0,1" />
            <Setter Property="Foreground" Value="#374151" />
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border
                            x:Name="border"
                            Padding="{TemplateBinding Padding}"
                            Background="{TemplateBinding Background}"
                            CornerRadius="3">
                            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center" />
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#F3F4F6" />
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#E5E7EB" />
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!--  Active Sidebar Button Style  -->
        <Style
            x:Key="SidebarButtonActive"
            BasedOn="{StaticResource SidebarButton}"
            TargetType="Button">
            <Setter Property="Background" Value="#EEF2FF" />
            <Setter Property="Foreground" Value="#6366F1" />
            <Setter Property="FontWeight" Value="Medium" />
        </Style>

        <!--  Expandable Section Style  -->
        <Style x:Key="ExpanderStyle" TargetType="Expander">
            <Setter Property="IsExpanded" Value="True" />
            <Setter Property="Margin" Value="0,2,0,6" />
            <Setter Property="Background" Value="#FFFFFF" />
            <Setter Property="BorderBrush" Value="#E5E7EB" />
            <Setter Property="BorderThickness" Value="1" />
            <Setter Property="FontSize" Value="13" />
            <Setter Property="FontWeight" Value="Medium" />
            <Setter Property="Foreground" Value="#374151" />
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="50" />
            <!--  Header  -->
            <RowDefinition Height="*" />
            <!--  Content Area  -->
            <RowDefinition Height="25" />
            <!--  Footer  -->
        </Grid.RowDefinitions>

        <!--  Header (Grid.Row="0")  -->
        <Border
            Grid.Row="0"
            Background="#374151"
            BorderBrush="#E5E7EB"
            BorderThickness="0,0,0,1">
            <Grid Margin="20,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*" />
                    <ColumnDefinition Width="Auto" />
                </Grid.ColumnDefinitions>

                <!--  App Title  -->
                <TextBlock
                    Grid.Column="0"
                    Margin="0,0,16,0"
                    VerticalAlignment="Center"
                    FontSize="20"
                    FontWeight="SemiBold"
                    Foreground="#F9FAFB"
                    Text="$($script:AppName) v$($script:AppVersion)"
                    TextTrimming="CharacterEllipsis" />

                <!--  Results Counter + Help/About  -->
                <StackPanel
                    Grid.Column="1"
                    VerticalAlignment="Center"
                    Orientation="Horizontal">
                    <StackPanel Orientation="Vertical" Background="#FF4C5B73" Height="49" Width="90">
                        <TextBlock Text="Results" FontSize="12" Foreground="#FFC1FFDB" HorizontalAlignment="Center" Margin="0,4,0,0"/>
                        <TextBlock x:Name="TotalResultCountText" Text="0" FontSize="18" FontWeight="Bold" Foreground="#FFEAEAEA" HorizontalAlignment="Center" TextAlignment="Center"/>
                    </StackPanel>
                    <Button x:Name="ButtonHelp" Content="Help" Width="70" Height="30" Margin="16,0,0,0" Background="#4B5563" Foreground="#F9FAFB" BorderBrush="#6B7280" Cursor="Hand" ToolTip="Hilfe und Kurzanleitung anzeigen"/>
                    <Button x:Name="ButtonAbout" Content="About" Width="70" Height="30" Margin="6,0,0,0" Background="#4B5563" Foreground="#F9FAFB" BorderBrush="#6B7280" Cursor="Hand" ToolTip="Versions- und Programminformationen"/>
                </StackPanel>
            </Grid>
        </Border>

        <!--  Content Area (Grid.Row="1")  -->
        <Grid Grid.Row="1" Margin="24,20,24,0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="320" />
                <!--  Sidebar  -->
                <ColumnDefinition Width="24" />
                <!--  Spacing  -->
                <ColumnDefinition Width="*" />
                <!--  Main Content  -->
            </Grid.ColumnDefinitions>

            <!--  Modern Sidebar with Categorized Reports  -->
            <ScrollViewer
                Grid.Column="0"
                Margin="0,0,0,10"
                HorizontalScrollBarVisibility="Disabled"
                VerticalScrollBarVisibility="Auto">
                <Border
                    Padding="16,16"
                    Background="#F8FAFC"
                    BorderBrush="#E5E7EB"
                    BorderThickness="1"
                    CornerRadius="6">
                    <StackPanel>
                        <!--  Sidebar Header  -->
                        <Grid Margin="0,0,0,16">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto" />
                                <RowDefinition Height="Auto" />
                            </Grid.RowDefinitions>
                            <TextBlock
                                Grid.Row="0"
                                Margin="0,0,0,8"
                                FontSize="16"
                                FontWeight="Bold"
                                Foreground="#374151"
                                Text="📊 Audit Reports" />
                        </Grid>

                        <!--  System Information  -->
                        <Expander
                            Header="🖥️ System Information"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonSystemInfo" Content="System Overview" Style="{StaticResource SidebarButton}" ToolTip="Retrieve system information" />
                                <Button x:Name="ButtonOSInfo" Content="OS Details" Style="{StaticResource SidebarButton}" ToolTip="Get operating system details" />
                                <Button x:Name="ButtonHardwareInfo" Content="Hardware Summary" Style="{StaticResource SidebarButton}" ToolTip="Display hardware information" />
                                <Button x:Name="ButtonCPUInfo" Content="CPU Details" Style="{StaticResource SidebarButton}" ToolTip="CPU specifications" />
                                <Button x:Name="ButtonMemoryInfo" Content="Memory Details" Style="{StaticResource SidebarButton}" ToolTip="Memory information" />
                                <Button x:Name="ButtonStorageInfo" Content="Storage Summary" Style="{StaticResource SidebarButton}" ToolTip="Disk and volume information" />
                                <Button x:Name="ButtonTimeSync" Content="Time Synchronization" Style="{StaticResource SidebarButton}" ToolTip="Time source, NTP servers and time service" />
                                <Button x:Name="ButtonPendingReboot" Content="Pending Reboot" Style="{StaticResource SidebarButton}" ToolTip="Pending restart and last boot time" />
                            </StackPanel>
                        </Expander>

                        <!--  Network Configuration  -->
                        <Expander
                            Header="🌐 Network Configuration"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonNetConfig" Content="IP Configuration" Style="{StaticResource SidebarButton}" ToolTip="Network IP settings" />
                                <Button x:Name="ButtonNetAdapters" Content="Network Adapters" Style="{StaticResource SidebarButton}" ToolTip="Network adapter status" />
                                <Button x:Name="ButtonTCPConnections" Content="Active Connections" Style="{StaticResource SidebarButton}" ToolTip="Listening and established TCP connections, UDP endpoints" />
                                <Button x:Name="ButtonFirewallRules" Content="Firewall Rules" Style="{StaticResource SidebarButton}" ToolTip="Active firewall rules" />
                                <Button x:Name="ButtonFirewallProfiles" Content="Firewall Profiles" Style="{StaticResource SidebarButton}" ToolTip="Firewall profile status and default actions" />
                            </StackPanel>
                        </Expander>

                        <!--  Services & Tasks  -->
                        <Expander
                            Header="⚙️ Services &amp; Tasks"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonAutomaticServices" Content="Automatic Services" Style="{StaticResource SidebarButton}" ToolTip="Services set to automatic" />
                                <Button x:Name="ButtonRunningServices" Content="Running Services" Style="{StaticResource SidebarButton}" ToolTip="Currently running services" />
                                <Button x:Name="ButtonScheduledTasks" Content="Scheduled Tasks" Style="{StaticResource SidebarButton}" ToolTip="Scheduled tasks with account, run level and action" />
                            </StackPanel>
                        </Expander>

                        <!--  Roles &amp; Features  -->
                        <Expander
                            Header="📦 Roles &amp; Features"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonDetectedRoles" Content="Detected Roles &amp; Applications" Style="{StaticResource SidebarButton}" ToolTip="Detect roles and server applications again and refresh the menu" />
                                <Button x:Name="ButtonInstalledFeatures" Content="Installed Features" Style="{StaticResource SidebarButton}" ToolTip="Windows features in use" />
                                <Button x:Name="ButtonInstalledPrograms" Content="Installed Programs" Style="{StaticResource SidebarButton}" ToolTip="Software inventory" />
                                <Button x:Name="ButtonWindowsUpdates" Content="Recent Updates" Style="{StaticResource SidebarButton}" ToolTip="Latest Windows patches" />
                                <Button x:Name="ButtonMissingUpdates" Content="Missing Updates" Style="{StaticResource SidebarButton}" ToolTip="Updates not yet installed (search can take several minutes)" />
                                <Button x:Name="ButtonUpdateSettings" Content="Windows Update Settings" Style="{StaticResource SidebarButton}" ToolTip="Update source and automatic update policy" />
                                <Button x:Name="ButtonServerBackup" Tag="Backup" Content="Windows Server Backup" Style="{StaticResource SidebarButton}" ToolTip="Windows Server Backup sets" />
                            </StackPanel>
                        </Expander>

                        <!--  PKI / Certificates  -->
                        <Expander
                            Header="🔐 PKI &amp; Certificates"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonInstalledCertificates" Content="Installed Certificates" Style="{StaticResource SidebarButton}" ToolTip="Local machine certificates" />
                                <Button x:Name="ButtonCertificateAuthorities" Content="Certificate Authorities" Style="{StaticResource SidebarButton}" ToolTip="Root and intermediate CAs" />
                                <Button x:Name="ButtonExpiringCertificates" Content="Expiring Certificates" Style="{StaticResource SidebarButton}" ToolTip="Expired certificates and certificates expiring in 90 days" />
                            </StackPanel>
                        </Expander>

                        <!--  IIS  -->
                        <Expander
                            Header="🌐 IIS Web Server"
                            Tag="IIS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonIISWebsites" Content="Websites" Style="{StaticResource SidebarButton}" ToolTip="IIS websites" />
                                <Button x:Name="ButtonIISAppPools" Content="Application Pools" Style="{StaticResource SidebarButton}" ToolTip="App pool configuration" />
                                <Button x:Name="ButtonIISBindings" Content="SSL Bindings" Style="{StaticResource SidebarButton}" ToolTip="SSL certificates and bindings" />
                            </StackPanel>
                        </Expander>

                        <!--  RDS / WTS  -->
                        <Expander
                            Header="🖥️ Remote Desktop Services"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonRDSCollections" Tag="RDSBroker" Content="Session Collections" Style="{StaticResource SidebarButton}" ToolTip="RDS session collections" />
                                <Button x:Name="ButtonRDSSessionHosts" Tag="RDSBroker" Content="Session Hosts" Style="{StaticResource SidebarButton}" ToolTip="RDS session hosts" />
                                <Button x:Name="ButtonRDSLicensing" Tag="RDSBroker RDSLicensing" Content="RDS Licensing" Style="{StaticResource SidebarButton}" ToolTip="RDS licensing configuration" />
                            </StackPanel>
                        </Expander>

                        <!--  DFS  -->
                        <Expander
                            Header="🔀 Distributed File System"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonDFSNamespaces" Tag="DFSN" Content="DFS Namespaces" Style="{StaticResource SidebarButton}" ToolTip="DFS namespace configuration" />
                                <Button x:Name="ButtonDFSReplication" Tag="DFSR" Content="Replication Groups" Style="{StaticResource SidebarButton}" ToolTip="DFS replication groups" />
                            </StackPanel>
                        </Expander>

                        <!--  Print Server  -->
                        <Expander
                            Header="🖨️ Print Server"
                            Tag="Print"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonPrinters" Content="Printers" Style="{StaticResource SidebarButton}" ToolTip="Print server printers" />
                                <Button x:Name="ButtonPrinterDrivers" Content="Printer Drivers" Style="{StaticResource SidebarButton}" ToolTip="Installed printer drivers" />
                            </StackPanel>
                        </Expander>

                        <!--  WSUS  -->
                        <Expander
                            Header="🔄 WSUS (Update Services)"
                            Tag="WSUS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonWSUSConfig" Content="WSUS Configuration" Style="{StaticResource SidebarButton}" ToolTip="WSUS server configuration" />
                                <Button x:Name="ButtonWSUSGroups" Content="Computer Groups" Style="{StaticResource SidebarButton}" ToolTip="WSUS computer target groups" />
                                <Button x:Name="ButtonWSUSUpdates" Content="Available Updates" Style="{StaticResource SidebarButton}" ToolTip="Available updates in WSUS" />
                            </StackPanel>
                        </Expander>

                        <!--  Hyper-V  -->
                        <Expander
                            Header="🔧 Hyper-V Virtualization"
                            Tag="HyperV"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonHyperVVMs" Content="Virtual Machines" Style="{StaticResource SidebarButton}" ToolTip="Hyper-V virtual machines" />
                                <Button x:Name="ButtonHyperVSwitches" Content="Virtual Switches" Style="{StaticResource SidebarButton}" ToolTip="Hyper-V virtual network switches" />
                                <Button x:Name="ButtonHyperVSnapshots" Content="Snapshots" Style="{StaticResource SidebarButton}" ToolTip="VM snapshots" />
                            </StackPanel>
                        </Expander>

                        <!--  NRAS / NPS  -->
                        <Expander
                            Header="🔒 Network Access Protection"
                            Tag="NPS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonNPASConfig" Content="NRAS/NPS Configuration" Style="{StaticResource SidebarButton}" ToolTip="Network Policy Server configuration" />
                                <Button x:Name="ButtonNASClients" Content="RADIUS NAS Clients" Style="{StaticResource SidebarButton}" ToolTip="RADIUS network access servers" />
                            </StackPanel>
                        </Expander>

                        <!--  KMS (Volume Activation)  -->
                        <Expander
                            Header="🔑 KMS (Volume Activation)"
                            Tag="KMS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonKMSConfig" Content="KMS Configuration" Style="{StaticResource SidebarButton}" ToolTip="Key Management Service configuration" />
                            </StackPanel>
                        </Expander>

                        <!--  WDS (Windows Deployment)  -->
                        <Expander
                            Header="📦 WDS (Deployment Services)"
                            Tag="WDS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonWDSConfig" Content="WDS Configuration" Style="{StaticResource SidebarButton}" ToolTip="Windows Deployment Services configuration" />
                                <Button x:Name="ButtonWDSBootImages" Content="Boot Images" Style="{StaticResource SidebarButton}" ToolTip="WDS boot images" />
                                <Button x:Name="ButtonWDSInstallImages" Content="Install Images" Style="{StaticResource SidebarButton}" ToolTip="WDS install images" />
                            </StackPanel>
                        </Expander>

                        <!--  Server Applications  -->
                        <Expander
                            Header="🏢 Server Applications"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonDetectedApplications" Content="Detected Applications" Style="{StaticResource SidebarButton}" ToolTip="Installed server applications with version, service, account, ports and configuration file" />
                                <Button x:Name="ButtonThirdPartyServices" Content="Third-Party Services" Style="{StaticResource SidebarButton}" ToolTip="All services whose program is not from Microsoft" />
                                <Button x:Name="ButtonSQLServer" Tag="SQLServer" Content="SQL Server" Style="{StaticResource SidebarButton}" ToolTip="SQL Server services (all instances)" />
                                <Button x:Name="ButtonSQLConfig" Tag="SQLServer" Content="SQL Server Configuration" Style="{StaticResource SidebarButton}" ToolTip="Edition, version, port, authentication mode and encryption per instance" />
                                <Button x:Name="ButtonExchange" Tag="Exchange" Content="Exchange Server" Style="{StaticResource SidebarButton}" ToolTip="Exchange services" />
                                <Button x:Name="ButtonSharePoint" Tag="SharePoint" Content="SharePoint" Style="{StaticResource SidebarButton}" ToolTip="SharePoint services" />
                            </StackPanel>
                        </Expander>

                        <!--  File Services &amp; SMB  -->
                        <Expander
                            Header="📁 File Services (SMB)"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonFileShares" Content="File Shares" Style="{StaticResource SidebarButton}" ToolTip="SMB file shares" />
                                <Button x:Name="ButtonSharePermissions" Content="Share Permissions" Style="{StaticResource SidebarButton}" ToolTip="Share permissions, flags write access for everyone" />
                                <Button x:Name="ButtonFileQuotas" Tag="FSRM" Content="File Quotas (FSRM)" Style="{StaticResource SidebarButton}" ToolTip="File Server Resource Manager quotas" />
                                <Button x:Name="ButtonShadowCopies" Content="Shadow Copies" Style="{StaticResource SidebarButton}" ToolTip="Volume shadow copies / snapshots" />
                            </StackPanel>
                        </Expander>

                        <!--  Failover Cluster  -->
                        <Expander
                            Header="🧩 Failover Cluster"
                            Tag="Cluster"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonADClustering" Content="Failover Clustering" Style="{StaticResource SidebarButton}" ToolTip="Failover cluster configuration" />
                            </StackPanel>
                        </Expander>

                        <!--  Advanced Active Directory  -->
                        <Expander
                            Header="🌳 AD Advanced Info"
                            Tag="ADDS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonADGPO" Content="Group Policy Summary" Style="{StaticResource SidebarButton}" ToolTip="GPO overview and statistics" />
                                <Button x:Name="ButtonADGroups" Content="Groups" Style="{StaticResource SidebarButton}" ToolTip="AD groups (scope, category)" />
                                <Button x:Name="ButtonADServiceAccounts" Content="Service Accounts (MSA/gMSA)" Style="{StaticResource SidebarButton}" ToolTip="Managed service accounts" />
                                <Button x:Name="ButtonADComputerSummary" Content="Computer Account Summary" Style="{StaticResource SidebarButton}" ToolTip="Computer accounts: enabled, disabled, stale, by OS" />
                                <Button x:Name="ButtonADPasswordPolicy" Content="Password Policy" Style="{StaticResource SidebarButton}" ToolTip="Default domain and fine-grained password policies" />
                                <Button x:Name="ButtonADReplSites" Content="Replication Sites" Style="{StaticResource SidebarButton}" ToolTip="Sites with subnets and domain controllers" />
                                <Button x:Name="ButtonADReplSubnets" Content="Replication Subnets" Style="{StaticResource SidebarButton}" ToolTip="AD subnets and site assignment" />
                                <Button x:Name="ButtonADSiteLinks" Content="Site Links" Style="{StaticResource SidebarButton}" ToolTip="AD site links (cost, interval)" />
                                <Button x:Name="ButtonADOptionalFeatures" Content="Optional Features" Style="{StaticResource SidebarButton}" ToolTip="AD optional features (e.g. Recycle Bin)" />
                                <Button x:Name="ButtonADDCServiceHealth" Content="DC Service Health" Style="{StaticResource SidebarButton}" ToolTip="NTDS, DFSR, DNS, KDC service status per DC" />
                                <Button x:Name="ButtonADDcdiag" Content="DC Diagnostics (dcdiag)" Style="{StaticResource SidebarButton}" ToolTip="dcdiag test results" />
                            </StackPanel>
                        </Expander>

                        <!--  Event Logs  -->
                        <Expander
                            Header="📋 Event Logs"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonSystemEvents" Content="System Events (24h)" Style="{StaticResource SidebarButton}" ToolTip="System event log" />
                                <Button x:Name="ButtonAppEvents" Content="Application Events (24h)" Style="{StaticResource SidebarButton}" ToolTip="Application event log" />
                                <Button x:Name="ButtonSecurityEvents" Content="Security Events (100)" Style="{StaticResource SidebarButton}" ToolTip="Security event log" />
                                <Button x:Name="ButtonFailedLogons" Content="Failed Logon Attempts" Style="{StaticResource SidebarButton}" ToolTip="Event ID 4625" />
                                <Button x:Name="ButtonAccountLockouts" Content="Account Lockouts" Style="{StaticResource SidebarButton}" ToolTip="Event ID 4740" />
                            </StackPanel>
                        </Expander>

                        <!--  Security  -->
                        <Expander
                            Header="🔒 Security &amp; Users"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonLocalUsers" Content="Local Users" Style="{StaticResource SidebarButton}" ToolTip="Local user accounts" />
                                <Button x:Name="ButtonLocalGroups" Content="Local Groups" Style="{StaticResource SidebarButton}" ToolTip="Local group membership" />
                                <Button x:Name="ButtonPrivilegeAudit" Content="Privilege Use Audit" Style="{StaticResource SidebarButton}" ToolTip="Event IDs 4672/4673/4674" />
                                <Button x:Name="ButtonDefender" Content="Microsoft Defender" Style="{StaticResource SidebarButton}" ToolTip="Defender status and signatures" />
                                <Button x:Name="ButtonUAC" Content="UAC Settings" Style="{StaticResource SidebarButton}" ToolTip="User Account Control configuration" />
                            </StackPanel>
                        </Expander>

                        <!--  Security Baseline  -->
                        <Expander
                            Header="🛡️ Security Baseline"
                            IsExpanded="True"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonLocalAdmins" Content="Local Administrators" Style="{StaticResource SidebarButton}" ToolTip="Members of the local Administrators group" />
                                <Button x:Name="ButtonCredentialProtection" Content="Credential Protection" Style="{StaticResource SidebarButton}" ToolTip="LSA protection, WDigest, NTLM, Credential Guard, Secure Boot, TPM" />
                                <Button x:Name="ButtonSmbSecurity" Content="SMB &amp; Legacy Protocols" Style="{StaticResource SidebarButton}" ToolTip="SMBv1, SMB signing and encryption, LLMNR, NetBIOS" />
                                <Button x:Name="ButtonTlsSettings" Content="TLS / SChannel" Style="{StaticResource SidebarButton}" ToolTip="SSL/TLS versions and .NET settings" />
                                <Button x:Name="ButtonRemoteAccess" Content="RDP &amp; WinRM Security" Style="{StaticResource SidebarButton}" ToolTip="Remote Desktop (NLA, encryption, members) and WinRM" />
                                <Button x:Name="ButtonServiceSecurity" Content="Service Accounts &amp; Paths" Style="{StaticResource SidebarButton}" ToolTip="Service accounts, unquoted paths, writable binaries" />
                                <Button x:Name="ButtonAutostart" Content="Autostart Entries" Style="{StaticResource SidebarButton}" ToolTip="Run keys, startup folders, Winlogon, IFEO, WMI consumers" />
                                <Button x:Name="ButtonAuditPolicy" Content="Audit Policy" Style="{StaticResource SidebarButton}" ToolTip="Effective advanced audit policy compared with a baseline" />
                                <Button x:Name="ButtonPowerShellSecurity" Content="PowerShell Security" Style="{StaticResource SidebarButton}" ToolTip="Logging, transcription, PowerShell 2.0, execution policy" />
                                <Button x:Name="ButtonEventLogSettings" Content="Event Log Settings" Style="{StaticResource SidebarButton}" ToolTip="Log size, retention and oldest event" />
                                <Button x:Name="ButtonBitLocker" Content="BitLocker" Style="{StaticResource SidebarButton}" ToolTip="Volume encryption and key protector types" />
                                <Button x:Name="ButtonLapsStatus" Content="LAPS Status" Style="{StaticResource SidebarButton}" ToolTip="Windows LAPS and legacy LAPS configuration" />
                            </StackPanel>
                        </Expander>

                        <!--  Active Directory  -->
                        <Expander
                            Header="🌳 Active Directory"
                            Tag="ADDS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonADDC" Content="Domain Controllers" Style="{StaticResource SidebarButton}" ToolTip="AD domain controller status" />
                                <Button x:Name="ButtonADDomain" Content="Domain Info" Style="{StaticResource SidebarButton}" ToolTip="AD domain properties" />
                                <Button x:Name="ButtonADForest" Content="Forest Info" Style="{StaticResource SidebarButton}" ToolTip="AD forest properties" />
                                <Button x:Name="ButtonADOUs" Content="Organizational Units" Style="{StaticResource SidebarButton}" ToolTip="AD OUs" />
                                <Button x:Name="ButtonADAdmins" Content="Domain Admins" Style="{StaticResource SidebarButton}" ToolTip="Domain admin members" />
                                <Button x:Name="ButtonADComputers" Content="Computer Accounts" Style="{StaticResource SidebarButton}" ToolTip="AD computer objects" />
                                <Button x:Name="ButtonADUsers" Content="User Accounts" Style="{StaticResource SidebarButton}" ToolTip="AD user account overview (enabled, disabled, locked, stale)" />
                                <Button x:Name="ButtonADFSMO" Content="FSMO Roles" Style="{StaticResource SidebarButton}" ToolTip="FSMO role holders" />
                                <Button x:Name="ButtonADReplStatus" Content="Replication Status" Style="{StaticResource SidebarButton}" ToolTip="AD replication status" />
                                <Button x:Name="ButtonADTrusts" Content="Trust Relationships" Style="{StaticResource SidebarButton}" ToolTip="AD domain trusts" />
                            </StackPanel>
                        </Expander>

                        <!--  DNS  -->
                        <Expander
                            Header="🔗 DNS Server"
                            Tag="DNS"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonDNSConfig" Content="DNS Configuration" Style="{StaticResource SidebarButton}" ToolTip="DNS server settings" />
                                <Button x:Name="ButtonDNSZones" Content="DNS Zones" Style="{StaticResource SidebarButton}" ToolTip="DNS zones" />
                                <Button x:Name="ButtonDNSForwarders" Content="DNS Forwarders" Style="{StaticResource SidebarButton}" ToolTip="DNS forwarders" />
                                <Button x:Name="ButtonDNSCache" Content="DNS Cache" Style="{StaticResource SidebarButton}" ToolTip="DNS cache entries" />
                                <Button x:Name="ButtonDNSRecords" Content="Resource Records" Style="{StaticResource SidebarButton}" ToolTip="DNS resource records (first zones)" />
                                <Button x:Name="ButtonDNSStatistics" Content="Server Statistics" Style="{StaticResource SidebarButton}" ToolTip="DNS server statistics" />
                                <Button x:Name="ButtonDNSScavenging" Content="Scavenging" Style="{StaticResource SidebarButton}" ToolTip="DNS scavenging settings" />
                                <Button x:Name="ButtonDNSSec" Content="DNSSEC Zones" Style="{StaticResource SidebarButton}" ToolTip="DNSSEC signing status per zone" />
                            </StackPanel>
                        </Expander>

                        <!--  DHCP  -->
                        <Expander
                            Header="📡 DHCP Server"
                            Tag="DHCP"
                            IsExpanded="False"
                            Style="{StaticResource ExpanderStyle}">
                            <StackPanel>
                                <Button x:Name="ButtonDHCPConfig" Content="DHCP Configuration" Style="{StaticResource SidebarButton}" ToolTip="DHCP server settings" />
                                <Button x:Name="ButtonDHCPv4Scopes" Content="IPv4 Scopes" Style="{StaticResource SidebarButton}" ToolTip="DHCP IPv4 scopes" />
                                <Button x:Name="ButtonDHCPv6Scopes" Content="IPv6 Scopes" Style="{StaticResource SidebarButton}" ToolTip="DHCP IPv6 scopes" />
                                <Button x:Name="ButtonDHCPReservations" Content="DHCP Reservations" Style="{StaticResource SidebarButton}" ToolTip="DHCP reservations" />
                                <Button x:Name="ButtonDHCPAuthorized" Content="Authorized Servers (AD)" Style="{StaticResource SidebarButton}" ToolTip="DHCP servers authorized in Active Directory" />
                                <Button x:Name="ButtonDHCPLeases" Content="Leases" Style="{StaticResource SidebarButton}" ToolTip="DHCP IPv4 leases" />
                                <Button x:Name="ButtonDHCPOptions" Content="Server Options" Style="{StaticResource SidebarButton}" ToolTip="DHCP IPv4 server options" />
                                <Button x:Name="ButtonDHCPScopeStats" Content="Scope Statistics" Style="{StaticResource SidebarButton}" ToolTip="DHCP IPv4 scope utilization" />
                                <Button x:Name="ButtonDHCPFailover" Content="Failover" Style="{StaticResource SidebarButton}" ToolTip="DHCP failover relationships" />
                            </StackPanel>
                        </Expander>
                    </StackPanel>
                </Border>
            </ScrollViewer>

            <!--  Results Section  -->
            <Border
                Grid.Column="2"
                Margin="0,0,0,10"
                Padding="20,16"
                Style="{StaticResource ModernCard}">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto" />
                        <RowDefinition Height="*" />
                    </Grid.RowDefinitions>

                    <!--  Results Header  -->
                    <Grid Grid.Row="0" Margin="0,0,0,16">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*" />
                            <ColumnDefinition Width="Auto" />
                        </Grid.ColumnDefinitions>
                        <TextBlock
                            Grid.Column="0"
                            Style="{StaticResource CategoryHeader}"
                            Text="Audit Results" />
                        <StackPanel Grid.Column="1" Orientation="Horizontal">
                            <Button
                                x:Name="ButtonExportCSV"
                                Margin="0,0,8,0"
                                Padding="8,4"
                                Content="Export CSV"
                                Style="{StaticResource ModernButton}"
                                ToolTip="Aktuelle Ergebnisse als CSV speichern" />
                            <Button
                                x:Name="ButtonExportHTML"
                                Margin="0,0,8,0"
                                Padding="8,4"
                                Content="Export HTML"
                                Style="{StaticResource ModernButton}"
                                ToolTip="Aktuelle Ergebnisse als HTML-Report speichern" />
                            <Button
                                x:Name="ButtonFullReport"
                                Margin="0,0,8,0"
                                Padding="8,4"
                                Content="Gesamtbericht"
                                Style="{StaticResource ModernButton}"
                                ToolTip="Alle Audits der vorhandenen Rollen nacheinander ausführen und je Bereich eine Datei (CSV, HTML oder beides) in einem Ordner ablegen" />
                            <Button
                                x:Name="ButtonClearOutput"
                                Padding="8,4"
                                Content="Clear Results"
                                Style="{StaticResource ModernButton}"
                                ToolTip="Ergebnisliste leeren" />
                        </StackPanel>
                    </Grid>

                    <DataGrid
                        x:Name="DataGridResults"
                        Grid.Row="1"
                        AlternatingRowBackground="#F8FAFC"
                        AutoGenerateColumns="True"
                        Background="White"
                        BorderBrush="#E5E7EB"
                        BorderThickness="1"
                        CanUserReorderColumns="True"
                        CanUserResizeColumns="True"
                        CanUserSortColumns="True"
                        GridLinesVisibility="Horizontal"
                        HeadersVisibility="Column"
                        IsReadOnly="True"
                        RowBackground="White">
                        <DataGrid.ColumnHeaderStyle>
                            <Style TargetType="DataGridColumnHeader">
                                <Setter Property="Background" Value="#F3F4F6" />
                                <Setter Property="Foreground" Value="#374151" />
                                <Setter Property="FontWeight" Value="SemiBold" />
                                <Setter Property="BorderBrush" Value="#E5E7EB" />
                                <Setter Property="BorderThickness" Value="0,0,1,1" />
                                <Setter Property="Padding" Value="12,8" />
                            </Style>
                        </DataGrid.ColumnHeaderStyle>
                        <DataGrid.CellStyle>
                            <Style TargetType="DataGridCell">
                                <Setter Property="Padding" Value="12,6" />
                                <Setter Property="BorderThickness" Value="0" />
                                <Style.Triggers>
                                    <Trigger Property="IsSelected" Value="True">
                                        <Setter Property="Background" Value="#EEF2FF" />
                                        <Setter Property="Foreground" Value="#6366F1" />
                                    </Trigger>
                                </Style.Triggers>
                            </Style>
                        </DataGrid.CellStyle>
                    </DataGrid>
                </Grid>
            </Border>
        </Grid>

        <!--  Footer (Grid.Row="2")  -->
        <Border
            Grid.Row="2"
            Background="#374151"
            BorderBrush="#E5E7EB"
            BorderThickness="0,1,0,0">
            <Grid Margin="20,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*" />
                    <ColumnDefinition Width="Auto" />
                    <ColumnDefinition Width="*" />
                </Grid.ColumnDefinitions>

                <TextBlock
                    Grid.Column="0"
                    VerticalAlignment="Center"
                    FontSize="11"
                    Foreground="#E5E7EB"
                    Text="$($script:AppName)  |  Version: v$($script:AppVersion)  |  Last Update: $($script:AppDate)"
                    TextTrimming="CharacterEllipsis" />

                <StackPanel
                    Grid.Column="1"
                    HorizontalAlignment="Center"
                    VerticalAlignment="Center"
                    Orientation="Horizontal">
                    <Ellipse x:Name="StatusIndicator" Width="16" Height="16" Fill="#10B981" Margin="0,0,8,0"/>
                    <TextBlock x:Name="StatusBarText" Text="Ready" FontWeight="Medium" Foreground="#FFFFBBBB" Margin="0,0,16,0" FontSize="16" Height="22" MaxWidth="900" TextTrimming="CharacterEllipsis"/>
                    <ProgressBar
                        x:Name="AuditProgressBar"
                        Width="140"
                        Height="8"
                        VerticalAlignment="Center"
                        Background="#4B5563"
                        BorderThickness="0"
                        Foreground="#6366F1"
                        IsIndeterminate="False"
                        Visibility="Collapsed" />
                </StackPanel>

                <StackPanel
                    Grid.Column="2"
                    HorizontalAlignment="Right"
                    VerticalAlignment="Center"
                    Orientation="Horizontal">
                    <TextBlock FontSize="11" Foreground="#E5E7EB" Text="© PhinIT  |  " />
                    <TextBlock
                        x:Name="linkWebsite"
                        Cursor="Hand"
                        FontSize="11"
                        Foreground="#93C5FD"
                        Text="www.phinit.de"
                        ToolTip="https://www.phinit.de öffnen" />
                </StackPanel>
            </Grid>
        </Border>
    </Grid>
</Window>
"@

# Add required assemblies
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# ============================================================================
# KATALOG DER SERVER-ANWENDUNGEN (Bereich "Server Applications")
# ============================================================================

# Exe/Service  Erkennung über Programmdatei bzw. Dienstname (Regex)
# Home         Installations- oder Datenordner; HomeArg = Aufrufparameter, der ihn überschreibt
# Config       Konfigurationsdateien, "a|b" = erste vorhandene; ConfigArg = Aufrufparameter mit der Datei
# Format       Leseverfahren (siehe ConvertFrom-ServerConfig); ohne Format wird nur der Pfad genannt
# Button       vorhandener Button mit eigenem Report; sonst wird der Button beim Start aus diesem Katalog erzeugt
# Platzhalter: {dir} = Ordner der Programmdatei, {root} = dessen übergeordneter Ordner, {home}, {programdata}, {systemprofile}
function Get-ServerApplicationCatalog {
    @(
        @{ Id = 'SQLServer'; Name = 'SQL Server'; Button = 'ButtonSQLServer'; Service = '^(MSSQLSERVER|MSSQL\$(?!MICROSOFT##).+|MSSQLServerOLAPService|MSOLAP\$.+|ReportServer.*|SQLServerReportingServices|MsDtsServer\d*)$' }
        @{ Id = 'Exchange'; Name = 'Exchange Server'; Button = 'ButtonExchange'; Service = '^MSExchangeServiceHost$' }
        @{ Id = 'SharePoint'; Name = 'SharePoint'; Button = 'ButtonSharePoint'; Service = '^SPAdminV4$' }

        # Webserver
        @{ Id = 'Apache'; Name = 'Apache HTTP Server'; Exe = '^(httpd|apache)\.exe$'; Home = '{root}'; HomeArg = '-d'; ConfigArg = '-f'; Config = '{home}\conf\httpd.conf'; Format = 'apache' }
        @{ Id = 'Nginx'; Name = 'nginx'; Exe = '^nginx\.exe$'; Home = '{dir}'; HomeArg = '-p'; ConfigArg = '-c'; Config = '{home}\conf\nginx.conf'; Format = 'nginx' }
        @{ Id = 'Tomcat'; Name = 'Apache Tomcat'; Exe = '^tomcat\d*\.exe$'; Home = '{root}'; Config = '{home}\conf\server.xml'; Format = 'xml' }
        @{ Id = 'Caddy'; Name = 'Caddy'; Exe = '^caddy.*\.exe$'; Home = '{dir}'; ConfigArg = '--config'; Config = '{home}\Caddyfile' }

        # Datenbanken und Suche
        @{ Id = 'MySQL'; Name = 'MySQL / MariaDB'; Exe = '^(mysqld.*|mariadbd)\.exe$'; Home = '{root}'; HomeArg = '--basedir'; ConfigArg = '--defaults-file'; Config = '{home}\my.ini|{home}\data\my.ini|{home}\my.cnf|{dir}\my.ini'; Format = 'ini' }
        @{ Id = 'PostgreSQL'; Name = 'PostgreSQL'; Exe = '^(pg_ctl|postgres)\.exe$'; Home = '{root}\data'; HomeArg = '-D'; Config = '{home}\postgresql.conf', '{home}\postgresql.auto.conf', '{home}\pg_hba.conf'; Format = 'conf' }
        @{ Id = 'MongoDB'; Name = 'MongoDB'; Exe = '^mongod\.exe$'; Home = '{dir}'; ConfigArg = '--config', '-f'; Config = '{home}\mongod.cfg'; Format = 'yaml' }
        @{ Id = 'Redis'; Name = 'Redis / Memurai'; Exe = '^(redis-server|memurai)\.exe$'; Home = '{dir}'; ConfigArg = '*.conf'; Config = '{home}\redis.windows-service.conf|{home}\redis.windows.conf|{home}\redis.conf|{home}\memurai.conf'; Format = 'conf' }
        @{ Id = 'Oracle'; Name = 'Oracle Database'; Exe = '^oracle\.exe$' }
        @{ Id = 'Firebird'; Name = 'Firebird'; Exe = '^(firebird|fbserver|fb_inet_server)\.exe$'; Home = '{dir}'; Config = '{home}\firebird.conf|{root}\firebird.conf'; Format = 'conf' }
        @{ Id = 'Elasticsearch'; Name = 'Elasticsearch'; Exe = '^elasticsearch-service.*\.exe$'; Home = '{root}'; Config = '{home}\config\elasticsearch.yml'; Format = 'yaml' }

        # Dateiübertragung, Fernzugriff und Mail
        @{ Id = 'FileZilla'; Name = 'FileZilla Server'; Exe = '^filezilla[ -]server\.exe$'; Home = '{dir}'; HomeArg = '--config-dir'; Config = '{home}\settings.xml|{home}\FileZilla Server.xml|{programdata}\filezilla-server\settings.xml|{systemprofile}\AppData\Local\filezilla-server\settings.xml'; Format = 'xml' }
        @{ Id = 'OpenSSH'; Name = 'OpenSSH Server'; Exe = '^sshd\.exe$'; Home = '{programdata}\ssh'; ConfigArg = '-f'; Config = '{home}\sshd_config'; Format = 'conf' }
        @{ Id = 'hMailServer'; Name = 'hMailServer'; Exe = '^hMailServer\.exe$'; Home = '{dir}'; Config = '{home}\hMailServer.INI'; Format = 'ini' }

        # Plattformen und Verwaltung
        @{ Id = 'Docker'; Name = 'Docker Engine'; Exe = '^dockerd\.exe$'; Home = '{programdata}\docker\config'; ConfigArg = '--config-file'; Config = '{home}\daemon.json'; Format = 'json' }
        @{ Id = 'RabbitMQ'; Name = 'RabbitMQ'; Service = '^RabbitMQ$' }
        @{ Id = 'Jenkins'; Name = 'Jenkins'; Exe = '^jenkins\.exe$'; Home = '{dir}'; Config = '{home}\jenkins.xml'; Format = 'xml' }
        @{ Id = 'Grafana'; Name = 'Grafana'; Exe = '^grafana(-server)?\.exe$'; Home = '{root}'; HomeArg = '--homepath'; ConfigArg = '--config'; Config = '{home}\conf\custom.ini|{home}\conf\defaults.ini'; Format = 'ini' }
        @{ Id = 'Veeam'; Name = 'Veeam Backup & Replication'; Exe = '^Veeam\.Backup\.Service\.exe$' }
        @{ Id = 'PRTG'; Name = 'PRTG Network Monitor'; Exe = '^PRTG Server\.exe$' }
    ) | ForEach-Object { [PSCustomObject]$_ }
}

# Je Anwendung ohne eigenen Button einen Button im Bereich "Server Applications" ergänzen (sichtbar erst nach der Erkennung)
$xamlNamespace = 'http://schemas.microsoft.com/winfx/2006/xaml'
$templateButton = $Global:XAML.SelectNodes("//*[local-name()='Button']") | Where-Object { $_.GetAttribute('Name', $xamlNamespace) -eq 'ButtonSharePoint' }
$script:ApplicationButtons = @{}
foreach ($application in @(Get-ServerApplicationCatalog | Where-Object { -not $_.Button })) {
    $node = $templateButton.CloneNode($true)
    [void]$node.SetAttribute('Name', $xamlNamespace, "ButtonApp$($application.Id)")
    $node.SetAttribute('Content', $application.Name)
    $node.SetAttribute('Tag', $application.Id)
    $node.SetAttribute('ToolTip', $(if ($application.Format) { 'Service, version, ports and configuration' } else { 'Service, version and ports' }))
    [void]$templateButton.ParentNode.AppendChild($node)
    $script:ApplicationButtons["ButtonApp$($application.Id)"] = $application
}

# Create WPF window
$reader = New-Object System.Xml.XmlNodeReader $Global:XAML
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Get control references
$DataGridResults = $window.FindName("DataGridResults")
$StatusBarText = $window.FindName("StatusBarText")
$TotalResultCountText = $window.FindName("TotalResultCountText")
$AuditProgressBar = $window.FindName("AuditProgressBar")
$StatusIndicator = $window.FindName("StatusIndicator")

# Variables for UI state
$script:ResultsCount = 0
$script:AllResults = @()
$script:CurrentButton = $null
$script:LastAuditTitle = $null

# Hintergrund-Audit (Runspace) – laufender Auftrag, Poll-Timer und alle Audit-Buttons (werden während eines Laufs deaktiviert)
$script:AuditJob = $null
$script:FullReport = $null
$script:AuditTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:AuditTimer.Interval = [TimeSpan]::FromMilliseconds(250)
$script:NonAuditButtons = @("ButtonExportCSV", "ButtonExportHTML", "ButtonFullReport", "ButtonClearOutput", "ButtonHelp", "ButtonAbout")
$script:AuditButtons = @(
    $Global:XAML.SelectNodes("//*[local-name()='Button']") |
        ForEach-Object { $_.GetAttribute("Name", "http://schemas.microsoft.com/winfx/2006/xaml") } |
        Where-Object { -not [string]::IsNullOrEmpty($_) -and $script:NonAuditButtons -notcontains $_ } |
        ForEach-Object { $window.FindName($_) } |
        Where-Object { $null -ne $_ }
)
# Buttons mit Rollenkennung (Tag am Button oder an der Kategorie): nur sichtbar, wenn die Rolle bzw. Anwendung vorhanden ist
$script:RoleButtons = @(
    foreach ($node in $Global:XAML.SelectNodes("//*[local-name()='Expander']//*[local-name()='Button']")) {
        $tag = $node.SelectSingleNode("(ancestor-or-self::*[@Tag])[last()]/@Tag")
        if ($null -eq $tag) { continue }
        [PSCustomObject]@{
            Button = $window.FindName($node.GetAttribute("Name", "http://schemas.microsoft.com/winfx/2006/xaml"))
            Roles  = @($tag.Value -split '\s+')
        }
    }
)

# Blendet die Reports nicht vorhandener Rollen und danach leere Kategorien aus; -ShowAll zeigt alles (Erkennung fehlgeschlagen)
function Update-RoleMenu {
    param([string[]]$Installed = @(), [switch]$ShowAll)
    $visible = [System.Windows.Visibility]::Visible
    $collapsed = [System.Windows.Visibility]::Collapsed
    foreach ($entry in $script:RoleButtons) {
        $found = $ShowAll -or @($entry.Roles | Where-Object { $Installed -contains $_ }).Count -gt 0
        $entry.Button.Visibility = if ($found) { $visible } else { $collapsed }
    }
    foreach ($entry in $script:RoleButtons) {
        # Button -> StackPanel -> Expander
        $panel = $entry.Button.Parent
        $panel.Parent.Visibility = if (@($panel.Children | Where-Object { $_.Visibility -eq $visible }).Count -gt 0) { $visible } else { $collapsed }
    }
}
Update-RoleMenu

# Hilfsfunktionen, die von Audit-Funktionen aufgerufen werden und daher zusätzlich in den Runspace übernommen werden
$script:AuditHelperFunctions = @("Get-WDSRootPath", "Get-AuditWinEvent", "Get-AuditEventData", "Get-AuditRegistryValue", "Get-AuditLocalGroupMember", "New-AuditCheck",
    "Get-ServerApplicationCatalog", "Get-ServerApplicationInstance", "Get-ServerApplicationConfigFile", "Get-CommandLineArgument", "ConvertFrom-ServerConfig", "Protect-ConfigValue", "Get-AuditFileVersion", "Get-ServerApplicationOverview")

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

# Schutz vor CSV-/Formel-Injection: Zeichenketten, die in Excel als Formel interpretiert würden, mit ' maskieren
# (Telefonnummern/negative Zahlen wie "+49 711 123" bzw. "-5" bleiben unverändert)
function ConvertTo-CsvSafeObject {
    param([Parameter(ValueFromPipeline = $true)][object]$InputObject)
    process {
        if ($null -eq $InputObject) { return }
        $safeRow = [ordered]@{}
        foreach ($prop in $InputObject.PSObject.Properties) {
            $val = $prop.Value
            if ($val -is [string] -and ($val -match '^[=@\t\r]' -or ($val -match '^[+-]' -and $val -notmatch '^[+-][\d\s()./-]*$'))) {
                $val = "'" + $val
            }
            $safeRow[$prop.Name] = $val
        }
        [PSCustomObject]$safeRow
    }
}

# Einheitlicher Export-Dateiname: <Bereich>_<Zeitstempel>[.<Endung>]; Leer- und Sonderzeichen werden zu "_"
function Get-ExportFileName {
    param(
        [AllowNull()][AllowEmptyString()][string]$Area,
        [string]$Extension
    )
    $safeArea = ($Area -replace '[^\p{L}\p{Nd}-]+', '_').Trim('_')
    if (-not $safeArea) { $safeArea = $script:AppName }
    $name = "${safeArea}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    if ($Extension) { $name += ".$Extension" }
    return $name
}

# Vereinheitlicht die Spalten: Die Tabelle übernimmt nur die Spalten der ersten Zeile, abweichende Felder späterer Zeilen gingen sonst in Anzeige und Export verloren
function ConvertTo-UniformRow {
    param([AllowNull()][AllowEmptyCollection()][object[]]$Rows)

    $signatures = [System.Collections.Generic.HashSet[string]]::new()
    $columns = [System.Collections.Generic.List[string]]::new()
    foreach ($row in $Rows) {
        if ($row -isnot [System.Management.Automation.PSCustomObject]) { return $Rows }
        $names = @($row.PSObject.Properties.Name)
        if ($signatures.Add($names -join '|')) {
            foreach ($name in $names) { if (-not $columns.Contains($name)) { $columns.Add($name) } }
        }
    }
    if ($signatures.Count -le 1) { return $Rows }

    foreach ($row in $Rows) {
        $values = [ordered]@{}
        foreach ($column in $columns) {
            $property = $row.PSObject.Properties[$column]
            $values[$column] = if ($null -ne $property) { $property.Value } else { $null }
        }
        [PSCustomObject]$values
    }
}

function Update-Output {
    param([PSObject[]]$Data)
    try {
        # Konvertiere alle Eingaben zu einem konsistenten Array-Format
        $processedData = New-Object System.Collections.Generic.List[Object]
        
        if ($null -eq $Data -or $Data.Count -eq 0) {
            $script:ResultsCount = 0
        } else {
            # Handle verschiedene Input-Typen
            foreach ($item in $Data) {
                if ($null -ne $item) {
                    # Wenn einzelnes Objekt (nicht in einem Array)
                    if ($item -is [System.Collections.IEnumerable] -and $item -isnot [string] -and $item -isnot [System.Collections.Specialized.OrderedDictionary]) {
                        foreach ($subitem in $item) {
                            $processedData.Add($subitem)
                        }
                    } else {
                        $processedData.Add($item)
                    }
                }
            }
            
            # Erstelle ObservableCollection
            $collection = New-Object System.Collections.ObjectModel.ObservableCollection[Object]
            foreach ($item in @(ConvertTo-UniformRow -Rows $processedData.ToArray())) {
                $collection.Add($item)
            }
            $script:ResultsCount = $collection.Count
            
            # UI-Update auf dem Dispatcher-Thread
            $window.Dispatcher.Invoke({
                try {
                    $DataGridResults.ItemsSource = $null
                    
                    # Auto-Generate Columns basierend auf den Daten
                    $DataGridResults.AutoGenerateColumns = $true
                    
                    $DataGridResults.ItemsSource = $collection
                    $TotalResultCountText.Text = $script:ResultsCount.ToString()
                    
                    # Force Refresh
                    $DataGridResults.Items.Refresh()
                } catch {
                    Write-Host "UI-Update Fehler: $_" -ForegroundColor Red
                }
            }, "Normal")
            
            return
        }
        
        # Fallback wenn Daten leer sind
        $window.Dispatcher.Invoke({
            $DataGridResults.ItemsSource = $null
            $TotalResultCountText.Text = "0"
        }, "Normal")
        
    } catch {
        Write-Host "Update-Output Fehler: $_" -ForegroundColor Red
        $window.Dispatcher.Invoke({
            try {
                $DataGridResults.ItemsSource = $null
                $TotalResultCountText.Text = "0"
            } catch {
                Write-Verbose $_.Exception.Message
            }
        }, "Normal")
    }
}

function Clear-Output {
    $DataGridResults.ItemsSource = @()
    $script:ResultsCount = 0
    $TotalResultCountText.Text = "0"
}

function Update-Status {
    param([string]$Status)
    $StatusBarText.Text = $Status
    $window.Dispatcher.Invoke([Action]{}, "Background")
}

# ============================================================================
# HINTERGRUND-AUSFÜHRUNG (RUNSPACE) – hält die GUI während eines Audits bedienbar
# ============================================================================

# Statusanzeige in der Fußzeile (wie ActiveDirectory_Audit): Grün = bereit, Gelb = Audit läuft, Rot = Fehler
function Set-StatusIndicator {
    param([ValidateSet('Ready', 'Busy', 'Error')][string]$State)
    if ($null -eq $StatusIndicator) { return }
    $color = switch ($State) { 'Busy' { '#F59E0B' } 'Error' { '#EF4444' } default { '#10B981' } }
    $StatusIndicator.Fill = [System.Windows.Media.BrushConverter]::new().ConvertFromString($color)
}

function Set-AuditUiBusy {
    param([bool]$Busy)
    # Während des Gesamtberichts bleiben die Audits auch zwischen zwei Bereichen gesperrt
    if ($null -ne $script:FullReport) { $Busy = $true }
    foreach ($button in $script:AuditButtons) { $button.IsEnabled = -not $Busy }
    foreach ($name in @("ButtonExportCSV", "ButtonExportHTML", "ButtonClearOutput")) { $window.FindName($name).IsEnabled = $null -eq $script:FullReport }
    $AuditProgressBar.IsIndeterminate = $Busy
    $AuditProgressBar.Visibility = if ($Busy) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
    $window.Cursor = if ($Busy) { [System.Windows.Input.Cursors]::AppStarting } else { $null }
    Set-StatusIndicator -State $(if ($Busy) { 'Busy' } else { 'Ready' })
}

function Remove-AuditJob {
    # Gibt PowerShell-Instanz und Runspace des aktuellen Auftrags frei
    $job = $script:AuditJob
    $script:AuditJob = $null
    if ($null -eq $job) { return }
    try { $job.PowerShell.Dispose() } catch { Write-Verbose $_.Exception.Message }
    try { $job.Runspace.Dispose() } catch { Write-Verbose $_.Exception.Message }
}

# Startet eine reine Datensammel-Funktion (Get-*) in einem eigenen Runspace.
# Nur die Funktionsdefinitionen werden übergeben – UI-Funktionen/-Controls werden im Runspace nie verwendet.
function Start-AuditJob {
    param(
        [Parameter(Mandatory = $true)][string]$FunctionName,
        [Parameter(Mandatory = $true)][string]$Status,
        [hashtable]$Parameters = @{}
    )
    if ($null -ne $script:AuditJob) {
        $StatusBarText.Text = "Bitte warten – es läuft bereits ein Audit ($($script:AuditJob.Status))"
        return
    }

    Update-Status $Status
    $runspace = $null
    $ps = $null
    try {
        $iss = [System.Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
        foreach ($name in (@($FunctionName) + $script:AuditHelperFunctions | Select-Object -Unique)) {
            $definition = (Get-Item -Path "function:\$name" -ErrorAction Stop).Definition
            $iss.Commands.Add((New-Object System.Management.Automation.Runspaces.SessionStateFunctionEntry -ArgumentList $name, $definition))
        }

        $runspace = [System.Management.Automation.Runspaces.RunspaceFactory]::CreateRunspace($iss)
        $runspace.Open()
        $ps = [System.Management.Automation.PowerShell]::Create()
        $ps.Runspace = $runspace
        [void]$ps.AddCommand($FunctionName)
        foreach ($key in $Parameters.Keys) { [void]$ps.AddParameter($key, $Parameters[$key]) }

        $script:AuditJob = [PSCustomObject]@{
            PowerShell   = $ps
            Runspace     = $runspace
            Handle       = $ps.BeginInvoke()
            FunctionName = $FunctionName
            Status       = $Status -replace '\.\.\.$', ''
            Started      = [DateTime]::Now
            Title        = $null
        }
        Set-AuditUiBusy $true
        $script:AuditTimer.Start()
    } catch {
        if ($null -ne $ps) { try { $ps.Dispose() } catch { Write-Verbose $_.Exception.Message } }
        if ($null -ne $runspace) { try { $runspace.Dispose() } catch { Write-Verbose $_.Exception.Message } }
        $script:AuditJob = $null
        Set-AuditUiBusy $false
        Update-Output @([PSCustomObject]@{"Fehler" = "Audit konnte nicht gestartet werden: $($_.Exception.Message)"})
        if ($FunctionName -eq 'Get-InstalledServerRole') { Update-RoleMenu -ShowAll }
        $StatusBarText.Text = "Fehler beim Start von $FunctionName"
        Set-StatusIndicator -State Error
    }
}

# Wird vom DispatcherTimer (UI-Thread) aufgerufen: Fortschritt anzeigen bzw. Ergebnis übernehmen
function Complete-AuditJob {
    $job = $script:AuditJob
    if ($null -eq $job) {
        $script:AuditTimer.Stop()
        return
    }

    $elapsed = ([DateTime]::Now - $job.Started).TotalSeconds
    if (-not $job.Handle.IsCompleted) {
        $StatusBarText.Text = "{0} ... ({1:N0} s)" -f $job.Status, $elapsed
        return
    }

    $script:AuditTimer.Stop()
    # Erst jetzt übernehmen: Bis hierhin zeigt die Tabelle noch die Ergebnisse des vorherigen Audits
    $script:LastAuditTitle = $job.Title
    $hadError = $false
    $errors = @()
    try {
        $results = $job.PowerShell.EndInvoke($job.Handle)
        $data = @($results | Where-Object { $null -ne $_ })
        $errors = @($job.PowerShell.Streams.Error | ForEach-Object { $_.ToString() } | Where-Object { $_ })
        foreach ($err in $errors) { Write-Warning "[$($job.FunctionName)] $err" }

        if ($data.Count -eq 0 -and $errors.Count -gt 0) {
            $data = @([PSCustomObject]@{"Fehler" = ($errors -join " | ")})
        } elseif ($data.Count -eq 0) {
            $data = @([PSCustomObject]@{"Information" = "Keine Daten gefunden"})
        }
        Update-Output $data

        if ($job.FunctionName -eq 'Get-InstalledServerRole') {
            # Ohne verwertbares Ergebnis lieber alle Reports anbieten als vorhandene Rollen zu verstecken
            $roles = @($data | Where-Object { $_.PSObject.Properties['Kennung'] })
            if ($roles.Count -gt 0) { Update-RoleMenu -Installed @($roles | Where-Object { $_.Installiert -eq 'Ja' } | ForEach-Object { $_.Kennung }) }
            else { Update-RoleMenu -ShowAll }
        }

        $statusText = "Fertig – {0} Ergebnis(se) in {1:N1} s" -f $script:ResultsCount, $elapsed
        if ($errors.Count -gt 0) {
            $statusText += " ($($errors.Count) Fehlermeldung(en), siehe Konsole)"
            $hadError = $true
        }
        $StatusBarText.Text = $statusText
    } catch {
        $hadError = $true
        Update-Output @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
        $StatusBarText.Text = "Fehler bei $($job.FunctionName): $($_.Exception.Message)"
        if ($job.FunctionName -eq 'Get-InstalledServerRole') { Update-RoleMenu -ShowAll }
    } finally {
        Remove-AuditJob
        Set-AuditUiBusy $false
        if ($hadError) { Set-StatusIndicator -State Error }
    }

    if ($null -ne $script:FullReport) {
        Save-FullReportItem -Rows $DataGridResults.ItemsSource -Errors $errors -Seconds $elapsed
        Step-FullReport
    }
}

$script:AuditTimer.Add_Tick({ Complete-AuditJob })

# Bereich (Button-Beschriftung) für Report-Titel und Export-Dateinamen merken; läuft nach dem eigenen Click-Handler des Buttons
$window.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler]{
    param($s, $e)
    $button = $e.OriginalSource
    if ($script:AuditButtons -notcontains $button) { return }
    if ($null -ne $script:AuditJob) {
        $script:AuditJob.Title = [string]$button.Content
    } else {
        $script:LastAuditTitle = [string]$button.Content
    }
})

# ============================================================================
# TABLE FORMATTING FUNCTIONS - REMOVED (Using DataGrid Now)
# ============================================================================

# Alle Ausgaben erfolgen jetzt direkt über DataGrid mit PSObjects
# Die alten Format-* Funktionen werden nicht mehr benötigt

# ============================================================================
# AUDIT FUNCTIONS
# ============================================================================

function Get-SystemInformation {
    try {
        $info = Get-ComputerInfo -ErrorAction Stop
        $data = @(
            [ordered]@{"Attribut" = "Computername"; "Wert" = $info.CsComputerName},
            [ordered]@{"Attribut" = "Domäne"; "Wert" = $info.CsDomain},
            [ordered]@{"Attribut" = "Betriebssystem"; "Wert" = $info.OsName},
            [ordered]@{"Attribut" = "Installationsdatum"; "Wert" = $info.OsInstallDate},
            [ordered]@{"Attribut" = "Letzter Boot"; "Wert" = $info.OsLastBootUpTime}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-OSDetails {
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $data = @(
            [ordered]@{"Eigenschaft" = "Caption"; "Wert" = $os.Caption},
            [ordered]@{"Eigenschaft" = "Version"; "Wert" = $os.Version},
            [ordered]@{"Eigenschaft" = "Build"; "Wert" = $os.BuildNumber},
            [ordered]@{"Eigenschaft" = "Gesamtarbeitsspeicher"; "Wert" = "$('{0:N0}' -f ($os.TotalVisibleMemorySize / 1024)) MB"},
            [ordered]@{"Eigenschaft" = "Freier Arbeitsspeicher"; "Wert" = "$('{0:N0}' -f ($os.FreePhysicalMemory / 1024)) MB"},
            [ordered]@{"Eigenschaft" = "Letzter Boot"; "Wert" = $os.LastBootUpTime}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-HardwareSummary {
    try {
        $hw = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        $data = @(
            [ordered]@{"Eigenschaft" = "Hersteller"; "Wert" = $hw.Manufacturer},
            [ordered]@{"Eigenschaft" = "Modell"; "Wert" = $hw.Model},
            [ordered]@{"Eigenschaft" = "Prozessoren"; "Wert" = $hw.NumberOfProcessors},
            [ordered]@{"Eigenschaft" = "Logische Kerne"; "Wert" = $hw.NumberOfLogicalProcessors},
            [ordered]@{"Eigenschaft" = "RAM (GB)"; "Wert" = "$('{0:N2}' -f ($hw.TotalPhysicalMemory / 1GB))"},
            [ordered]@{"Eigenschaft" = "Systemtyp"; "Wert" = $hw.SystemType}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-CPUDetails {
    try {
        $architectures = @{ 0 = "x86"; 5 = "ARM"; 9 = "x64"; 12 = "ARM64" }
        return @(Get-CimInstance Win32_Processor -ErrorAction Stop) | ForEach-Object {
            [PSCustomObject]@{
                "Sockel" = $_.SocketDesignation
                "Name" = $_.Name
                "Kerne" = $_.NumberOfCores
                "Logische Prozessoren" = $_.NumberOfLogicalProcessors
                "Takt GHz" = [Math]::Round($_.MaxClockSpeed / 1000, 2)
                "Architektur" = if ($architectures.ContainsKey([int]$_.Architecture)) { $architectures[[int]$_.Architecture] } else { [string]$_.Architecture }
                "L3-Cache KB" = $_.L3CacheSize
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-MemoryDetails {
    try {
        $mem = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction Stop)
        $data = [System.Collections.Generic.List[object]]::new()
        $data.Add([ordered]@{"Eigenschaft" = "Anzahl Module"; "Wert" = $mem.Count})
        foreach ($m in $mem) {
            $data.Add([ordered]@{
                "Eigenschaft" = $m.PartNumber
                "Wert" = "$('{0:N2}' -f ($m.Capacity / 1GB)) GB @ $($m.Speed) MHz"
            })
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-StorageSummary {
    try {
        $disks = Get-CimInstance Win32_LogicalDisk -ErrorAction Stop | Where-Object DriveType -eq 3
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($disk in $disks) {
            if ($disk.Size -gt 0) {
                $used = '{0:N2}' -f (($disk.Size - $disk.FreeSpace) / 1GB)
                $total = '{0:N2}' -f ($disk.Size / 1GB)
                $percent = [math]::Round((($disk.Size - $disk.FreeSpace) / $disk.Size) * 100, 2)
                $freePercent = [math]::Round(100 - $percent, 2)
            } else {
                $used = "0"
                $total = "0"
                $percent = "0"
                $freePercent = "100"
            }
            $data.Add([ordered]@{
                "Laufwerk" = $disk.Name
                "Gesamt GB" = $total
                "Belegt GB" = $used
                "Frei %" = $freePercent
                "Bewertung" = if (-not ($disk.Size -gt 0)) { "Info" } elseif ($freePercent -lt 5) { "Risiko: unter 5 % frei" } elseif ($freePercent -lt 15) { "Prüfen: unter 15 % frei" } else { "OK" }
            })
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-NetworkConfiguration {
    try {
        return @(Get-NetIPConfiguration -ErrorAction Stop) | ForEach-Object {
            [PSCustomObject]@{
                "Interface" = $_.InterfaceAlias
                "IPv4" = (@($_.IPv4Address | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', ')
                "IPv6" = (@($_.IPv6Address | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', ')
                "Gateway" = (@($_.IPv4DefaultGateway.NextHop) -join ', ')
                "DNS" = (@($_.DNSServer | ForEach-Object { $_.ServerAddresses }) -join ', ')
                "DHCP" = [string]$_.NetIPv4Interface.Dhcp
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-NetworkAdapters {
    try {
        $adapters = Get-NetAdapter -ErrorAction Stop
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($adapter in $adapters) {
            # Getrennte Adapter melden 0 oder einen Platzhalter statt einer Geschwindigkeit
            $speedGbps = if ([string]$adapter.Status -eq 'Up') { '{0:N2}' -f ([double]$adapter.Speed / 1000000000) } else { '-' }
            $data.Add([ordered]@{
                "Name" = $adapter.Name
                "Status" = $adapter.Status
                "Speed Gbps" = $speedGbps
                "MAC" = $adapter.MacAddress
            })
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ActiveConnections {
    try {
        # Prozessliste einmal laden statt einmal je Verbindung
        $processes = @{}
        foreach ($process in Get-Process -ErrorAction SilentlyContinue) { $processes[[int]$process.Id] = $process.ProcessName }
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($conn in @(Get-NetTCPConnection -State Listen, Established -ErrorAction Stop | Sort-Object @{ Expression = { [string]$_.State }; Descending = $true }, LocalPort)) {
            $data.Add([PSCustomObject]@{
                "Protokoll" = "TCP"
                "Status" = [string]$conn.State
                "Lokal" = "$($conn.LocalAddress):$($conn.LocalPort)"
                "Remote" = if ([string]$conn.State -eq 'Listen') { $null } else { "$($conn.RemoteAddress):$($conn.RemotePort)" }
                "PID" = $conn.OwningProcess
                "Prozess" = $processes[[int]$conn.OwningProcess]
            })
        }
        foreach ($endpoint in @(Get-NetUDPEndpoint -ErrorAction SilentlyContinue | Sort-Object LocalPort)) {
            $data.Add([PSCustomObject]@{
                "Protokoll" = "UDP"
                "Status" = "Offen"
                "Lokal" = "$($endpoint.LocalAddress):$($endpoint.LocalPort)"
                "Remote" = $null
                "PID" = $endpoint.OwningProcess
                "Prozess" = $processes[[int]$endpoint.OwningProcess]
            })
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-FirewallRules {
    try {
        # ActiveStore enthält lokale und per Gruppenrichtlinie verteilte Regeln. Filter gesammelt laden: eine Abfrage je Regel dauert Minuten
        $rules = @(Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop | Where-Object { [string]$_.Enabled -eq 'True' })
        if ($rules.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine aktivierten Firewall-Regeln gefunden"})
        }
        $ports = @{}; $programs = @{}; $addresses = @{}
        foreach ($filter in Get-NetFirewallPortFilter -PolicyStore ActiveStore -ErrorAction SilentlyContinue) { $ports[$filter.InstanceID] = $filter }
        foreach ($filter in Get-NetFirewallApplicationFilter -PolicyStore ActiveStore -ErrorAction SilentlyContinue) { $programs[$filter.InstanceID] = $filter }
        foreach ($filter in Get-NetFirewallAddressFilter -PolicyStore ActiveStore -ErrorAction SilentlyContinue) { $addresses[$filter.InstanceID] = $filter }
        return $rules | Sort-Object @{ Expression = { [string]$_.Direction } }, DisplayName | ForEach-Object {
            $port = $ports[$_.InstanceID]
            $program = $programs[$_.InstanceID].Program
            $remote = @($addresses[$_.InstanceID].RemoteAddress) -join ', '
            $isOpen = [string]$_.Direction -eq 'Inbound' -and [string]$_.Action -eq 'Allow' -and $remote -eq 'Any' -and $program -eq 'Any' -and "$($port.LocalPort)" -eq 'Any'
            [PSCustomObject]@{
                "Name" = $_.DisplayName
                "Richtung" = [string]$_.Direction
                "Aktion" = [string]$_.Action
                "Profil" = [string]$_.Profile
                "Protokoll" = $port.Protocol
                "Lokaler Port" = @($port.LocalPort) -join ', '
                "Remote-Adresse" = $remote
                "Programm" = $program
                "Quelle" = [string]$_.PolicyStoreSourceType
                "Bewertung" = if ($isOpen) { "Prüfen: alle Ports, Programme und Adressen erlaubt" } else { "OK" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-AutomaticServices {
    try {
        # Verzögerter/ausgelöster Start: Solche Dienste dürfen gestoppt sein und werden deshalb gekennzeichnet
        return @(Get-CimInstance -ClassName Win32_Service -Filter "StartMode='Auto'" -ErrorAction Stop | Sort-Object State, Name -Descending) | ForEach-Object {
            $trigger = Test-Path -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\$($_.Name)\TriggerInfo"
            [PSCustomObject]@{
                "Name" = $_.Name
                "Status" = $_.State
                "Display" = $_.DisplayName
                "Start" = if ($trigger) { "Automatisch (Trigger)" } elseif ($_.DelayedAutoStart) { "Automatisch (verzögert)" } else { "Automatisch" }
                "Bewertung" = if ($_.State -eq 'Running') { "OK" } elseif ($trigger) { "OK (startet bei Bedarf)" } else { "Prüfen: läuft nicht" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-RunningServices {
    try {
        $services = Get-Service -ErrorAction Stop | Where-Object Status -eq 'Running' | Sort-Object Name
        return $services | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Display" = $_.DisplayName} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ScheduledTasks {
    try {
        # Ausführendes Konto und Aktion anzeigen; deaktivierte Tasks bleiben sichtbar
        return @(Get-ScheduledTask -ErrorAction Stop | Sort-Object TaskPath, TaskName) | ForEach-Object {
            [PSCustomObject]@{
                "Path" = $_.TaskPath
                "Name" = $_.TaskName
                "State" = [string]$_.State
                "Konto" = if ($_.Principal.UserId) { $_.Principal.UserId } else { $_.Principal.GroupId }
                "Höchste Rechte" = if ([string]$_.Principal.RunLevel -eq 'Highest') { "Ja" } else { "Nein" }
                "Aktion" = (@($_.Actions | ForEach-Object { if ($_.Execute) { "$($_.Execute) $($_.Arguments)".Trim() } else { "COM: $($_.ClassId)" } }) -join '; ')
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-InstalledFeatures {
    try {
        $features = Get-WindowsFeature -ErrorAction Stop | Where-Object Installed -eq $true | Select-Object Name, DisplayName, FeatureType
        return $features | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Display" = $_.DisplayName; "Type" = $_.FeatureType} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-InstalledPrograms {
    try {
        # Registry statt Win32_Product (Win32_Product ist langsam und löst MSI-Konsistenzprüfungen/Reparaturen aus)
        $uninstallPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )
        $programs = Get-ItemProperty -Path $uninstallPaths -ErrorAction SilentlyContinue |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_.DisplayName) } |
            Select-Object @{Name='Name';Expression={$_.DisplayName}}, @{Name='Version';Expression={$_.DisplayVersion}}, @{Name='Vendor';Expression={$_.Publisher}} |
            Sort-Object Name, Version, Vendor -Unique
        return $programs | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Version" = $_.Version; "Vendor" = $_.Vendor} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-WindowsUpdates {
    try {
        $updates = Get-HotFix -ErrorAction Stop | Sort-Object InstalledOn -Descending | Select-Object -First 20
        return $updates | ForEach-Object { [PSCustomObject]@{"KB" = $_.HotFixID; "InstalledOn" = $_.InstalledOn; "Description" = $_.Description} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# Get-WinEvent wirft bei leerem Ergebnis "No events were found..." (NoMatchingEventsFound) – das ist kein Fehler,
# sondern ein leeres Ergebnis. Alle anderen Fehler (z.B. Zugriff verweigert) werden weitergereicht.
function Get-AuditWinEvent {
    param(
        [Parameter(Mandatory = $true)][hashtable]$FilterHashtable,
        [int]$MaxEvents = 50
    )
    try {
        Get-WinEvent -FilterHashtable $FilterHashtable -MaxEvents $MaxEvents -ErrorAction Stop
    } catch {
        if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { return }
        throw
    }
}

# Liest die benannten Felder eines Ereignisses (EventData) – unabhängig von der Sprache der Meldung
function Get-AuditEventData {
    param([Parameter(Mandatory = $true)]$EventRecord)
    $fields = @{}
    foreach ($node in ([xml]$EventRecord.ToXml()).Event.EventData.Data) {
        if ($node.Name) { $fields[[string]$node.Name] = [string]$node.'#text' }
    }
    return $fields
}

# Registrywert lesen; $null, wenn Schlüssel oder Wert fehlen
function Get-AuditRegistryValue {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Name
    )
    $item = Get-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $null }
    return $item.$Name
}

# Mitglieder einer lokalen Gruppe über ADSI: Get-LocalGroupMember bricht bei verwaisten SIDs ab und fehlt auf Domänencontrollern
function Get-AuditLocalGroupMember {
    param([Parameter(Mandatory = $true)][string]$GroupName)
    $group = [ADSI]"WinNT://$env:COMPUTERNAME/$GroupName,group"
    foreach ($member in @($group.psbase.Invoke('Members'))) {
        $type = $member.GetType()
        $adsPath = [string]$type.InvokeMember('ADsPath', 'GetProperty', $null, $member, $null)
        $sidBytes = $type.InvokeMember('objectSid', 'GetProperty', $null, $member, $null)
        [PSCustomObject]@{
            "Name"  = ($adsPath -replace '^WinNT://' -replace '/', '\')
            "Class" = [string]$type.InvokeMember('Class', 'GetProperty', $null, $member, $null)
            "SID"   = (New-Object System.Security.Principal.SecurityIdentifier([byte[]]$sidBytes, 0)).Value
        }
    }
}

# Einheitliche Zeile für Einstellungs-Audits
function New-AuditCheck {
    param([string]$Setting, $Value, [string]$Recommended = '', [string]$Rating = 'Info')
    [PSCustomObject]@{
        "Einstellung" = $Setting
        "Wert"        = if ($null -eq $Value -or [string]$Value -eq '') { "Nicht konfiguriert" } else { [string]$Value }
        "Empfohlen"   = $Recommended
        "Bewertung"   = $Rating
    }
}

function Get-SystemEvents {
    try {
        $events = @(Get-AuditWinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-1)} -MaxEvents 500)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine System Events gefunden"})
        }
        return $events | ForEach-Object {
            [PSCustomObject]@{
                "Zeit" = $_.TimeCreated
                "ID" = $_.Id
                "Level" = $_.LevelDisplayName
                "Quelle" = $_.ProviderName
                "Message" = ([string]$_.Message -replace '\s+', ' ').Trim()
            } 
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ApplicationEvents {
    try {
        $events = @(Get-AuditWinEvent -FilterHashtable @{LogName='Application'; StartTime=(Get-Date).AddDays(-1)} -MaxEvents 500)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Application Events gefunden"})
        }
        return $events | ForEach-Object { 
            [PSCustomObject]@{
                "Zeit" = $_.TimeCreated
                "ID" = $_.Id
                "Level" = $_.LevelDisplayName
                "Quelle" = $_.ProviderName
                "Message" = ([string]$_.Message -replace '\s+', ' ').Trim()
            } 
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-SecurityEvents {
    try {
        $events = @(Get-AuditWinEvent -FilterHashtable @{LogName='Security'} -MaxEvents 100)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Security Events gefunden"})
        }
        return $events | ForEach-Object { 
            [PSCustomObject]@{
                "Zeit" = $_.TimeCreated
                "ID" = $_.Id
                "Level" = $_.LevelDisplayName
                "Quelle" = $_.ProviderName
                "Message" = ([string]$_.Message -replace '\s+', ' ').Trim()
            } 
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-FailedLogons {
    try {
        # Domänencontroller protokollieren Fehlversuche an anderen Systemen als 4771 (Kerberos) und 4776 (NTLM).
        # 4776 entsteht auch bei Erfolg, deshalb der Filter auf das Schlüsselwort "Überwachung gescheitert".
        $filter = @{LogName='Security'; ID=4625}
        if ((Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2) {
            $filter = @{LogName='Security'; ID=4625, 4771, 4776; Keywords=4503599627370496}
        }
        $events = @(Get-AuditWinEvent -FilterHashtable $filter -MaxEvents 500)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine fehlgeschlagenen Anmeldungen gefunden"})
        }
        $reasons = @{
            '0xc0000064' = 'Benutzer unbekannt'; '0xc000006a' = 'Falsches Kennwort'; '0xc0000234' = 'Konto gesperrt'; '0xc0000072' = 'Konto deaktiviert'
            '0xc0000071' = 'Kennwort abgelaufen'; '0xc0000193' = 'Konto abgelaufen'; '0xc000006f' = 'Außerhalb der Anmeldezeiten'; '0xc0000070' = 'Arbeitsstation nicht erlaubt'
            '0x6' = 'Benutzer unbekannt'; '0x12' = 'Konto deaktiviert, gesperrt oder abgelaufen'; '0x17' = 'Kennwort abgelaufen'; '0x18' = 'Falsches Kennwort'; '0x25' = 'Zeitabweichung zum DC'
            '0xc000015b' = 'Anmeldetyp nicht erlaubt'; '0xc0000224' = 'Kennwortänderung erforderlich'; '0xc0000133' = 'Zeitabweichung zum DC'
        }
        return $events | ForEach-Object {
            $d = Get-AuditEventData -EventRecord $_
            $code = if ($d['SubStatus'] -and $d['SubStatus'] -ne '0x0') { $d['SubStatus'].ToLower() } else { "$($d['Status'])".ToLower() }
            [PSCustomObject]@{
                "Zeit" = $_.TimeCreated
                "Ereignis" = $_.Id
                "Benutzer" = "$($d['TargetDomainName'])\$($d['TargetUserName'])".Trim('\')
                "Quell-IP" = "$($d['IpAddress'])" -replace '^::ffff:', ''
                "Arbeitsstation" = if ($d['WorkstationName']) { $d['WorkstationName'] } else { $d['Workstation'] }
                "Anmeldetyp" = $d['LogonType']
                "Grund" = if ($reasons.ContainsKey($code)) { $reasons[$code] } else { $code }
                "Protokoll" = switch ($_.Id) { 4771 { 'Kerberos' } 4776 { 'NTLM' } default { $d['AuthenticationPackageName'] } }
                "Prozess" = $d['ProcessName']
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-AccountLockouts {
    try {
        $events = @(Get-AuditWinEvent -FilterHashtable @{LogName='Security'; ID=4740} -MaxEvents 500)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Account-Sperren gefunden (Domänenkonten: auf dem PDC-Emulator prüfen)"})
        }
        return $events | ForEach-Object {
            $d = Get-AuditEventData -EventRecord $_
            # TargetDomainName enthält bei Ereignis 4740 den Namen des auslösenden Computers
            [PSCustomObject]@{ "Zeit" = $_.TimeCreated; "Gesperrtes Konto" = $d['TargetUserName']; "Auslösender Computer" = $d['TargetDomainName']; "Gemeldet von" = $_.MachineName }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-LocalUsers {
    try {
        if ((Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2) {
            return @([PSCustomObject]@{"Information" = "Domänencontroller haben keine lokalen Benutzer – siehe Active Directory > User Accounts"})
        }
        return @(Get-LocalUser -ErrorAction Stop) | ForEach-Object {
            [PSCustomObject]@{
                "Name" = $_.Name
                "Enabled" = if ($_.Enabled) {"Ja"} else {"Nein"}
                "Integriert" = switch -Regex ($_.SID.Value) { '-500$' {"Administrator"} '-501$' {"Gast"} default {""} }
                "LastLogon" = $_.LastLogon
                "PasswordLastSet" = $_.PasswordLastSet
                "PwdRequired" = if ($_.PasswordRequired) {"Ja"} else {"Nein"}
                "PwdExpires" = if ($_.PasswordExpires) { $_.PasswordExpires } else { "Nie" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-LocalGroups {
    try {
        # Win32_Group funktioniert auch auf Domänencontrollern (dort: integrierte Gruppen)
        $groups = @(Get-CimInstance Win32_Group -Filter "LocalAccount=True" -ErrorAction Stop | Sort-Object Name)
        return $groups | ForEach-Object {
            $group = $_
            try {
                $members = @(Get-AuditLocalGroupMember -GroupName $group.Name)
                $names = $members.Name -join ', '
                $count = $members.Count
            } catch {
                $names = "Nicht lesbar: $($_.Exception.Message)"
                $count = $null
            }
            [PSCustomObject]@{"Name" = $group.Name; "Anzahl" = $count; "Mitglieder" = $names; "SID" = $group.SID; "Description" = $group.Description}
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-PrivilegeAudit {
    try {
        $events = @(Get-AuditWinEvent -FilterHashtable @{LogName='Security'; ID=4672,4673,4674} -MaxEvents 5000)
        if ($events.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Privilege-Audit Events gefunden"})
        }
        # Anmeldungen von SYSTEM, Dienst-, Computer- und Desktopkonten verdecken sonst die Benutzerkonten
        $rows = foreach ($event in $events) {
            $d = Get-AuditEventData -EventRecord $event
            if ("$($d['SubjectUserSid'])" -match '^S-1-5-(18|19|20|80-.+|82-.+|90-.+|96-.+)$' -or "$($d['SubjectUserName'])".EndsWith('$')) { continue }
            [PSCustomObject]@{
                "Zeit" = $event.TimeCreated
                "ID" = $event.Id
                "Benutzer" = "$($d['SubjectDomainName'])\$($d['SubjectUserName'])".Trim('\')
                "Rechte" = ("$($d['PrivilegeList'])" -replace '\s+', ' ').Trim()
                "Prozess" = $d['ProcessName']
            }
        }
        $rows = @($rows | Select-Object -First 500)
        if ($rows.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Ereignisse von Benutzerkonten in den letzten $($events.Count) Privilege-Audit Events gefunden"})
        }
        return $rows
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# AD Functions (String alt noch umgestellt auf PSObjects)
function Get-ADDomainInfo {
    try {
        $domain = Get-ADDomain -ErrorAction Stop
        return @(
            [PSCustomObject]@{"Property" = "Name"; "Value" = $domain.DNSRoot},
            [PSCustomObject]@{"Property" = "NetBIOS"; "Value" = $domain.NetBIOSName},
            [PSCustomObject]@{"Property" = "Funktionsebene"; "Value" = [string]$domain.DomainMode},
            [PSCustomObject]@{"Property" = "Domänen-SID"; "Value" = [string]$domain.DomainSID},
            [PSCustomObject]@{"Property" = "PDC"; "Value" = $domain.PDCEmulator},
            [PSCustomObject]@{"Property" = "Untergeordnete Domänen"; "Value" = @($domain.ChildDomains) -join ', '}
        )
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DNSZones {
    try {
        return @(Get-DnsServerZone -ErrorAction Stop) | ForEach-Object {
            $issues = @()
            if ([string]$_.DynamicUpdate -eq 'NonsecureAndSecure') { $issues += "Unsichere dynamische Updates" }
            if ([string]$_.SecureSecondaries -eq 'TransferAnyServer') { $issues += "Zonentransfer an jeden Server" }
            [PSCustomObject]@{
                "Zone" = $_.ZoneName
                "Type" = [string]$_.ZoneType
                "AD-integriert" = $_.IsDsIntegrated
                "DynamicUpdate" = [string]$_.DynamicUpdate
                "Zonentransfer" = [string]$_.SecureSecondaries
                "Bewertung" = if ($issues.Count -gt 0) { "Risiko: " + ($issues -join '; ') } else { "OK" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-FileShares {
    try {
        $shares = Get-SmbShare -ErrorAction Stop | Select-Object Name, Path, Description, ShareType, EncryptData
        return $shares | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Path" = $_.Path; "Type" = [string]$_.ShareType; "Verschlüsselt" = $_.EncryptData; "Description" = $_.Description} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-IISWebsites {
    try {
        Import-Module WebAdministration -ErrorAction Stop
        $sites = Get-Website -ErrorAction Stop | Select-Object Name, State, PhysicalPath
        return $sites | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "State" = $_.State; "Path" = $_.PhysicalPath} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "IIS: " + $_.Exception.Message})
    }
}

function Get-RDSCollections {
    try {
        $collections = Get-RDSessionCollection -ErrorAction Stop | Select-Object CollectionName, CollectionDescription
        return $collections | ForEach-Object { [PSCustomObject]@{"Name" = $_.CollectionName; "Description" = $_.CollectionDescription} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "RDS: " + $_.Exception.Message})
    }
}

# ============================================================================
# EXTENDED AD FUNCTIONS
# ============================================================================

function Get-ADForestInfo {
    try {
        $forest = Get-ADForest -ErrorAction Stop
        $data = @(
            [ordered]@{"Property" = "Name"; "Value" = $forest.Name},
            [ordered]@{"Property" = "Mode"; "Value" = $forest.ForestMode},
            [ordered]@{"Property" = "Domains"; "Value" = ($forest.Domains | Measure-Object).Count},
            [ordered]@{"Property" = "Sites"; "Value" = ($forest.Sites | Measure-Object).Count}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADOUs {
    try {
        $ous = Get-ADOrganizationalUnit -Filter * -ErrorAction Stop | Select-Object Name, DistinguishedName | Sort-Object Name
        return $ous | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "DN" = $_.DistinguishedName} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADDomainAdmins {
    try {
        # Gruppe über well-known RID 512 ermitteln (Name ist sprachabhängig, z.B. "Domänen-Admins"); -Recursive löst verschachtelte Gruppen auf
        $domainAdminsSid = "$((Get-ADDomain -ErrorAction Stop).DomainSID.Value)-512"
        $direct = @(Get-ADGroupMember -Identity $domainAdminsSid -ErrorAction Stop | ForEach-Object { $_.SID.Value })
        return @(Get-ADGroupMember -Identity $domainAdminsSid -Recursive -ErrorAction Stop) | ForEach-Object {
            $user = if ($_.objectClass -eq 'user') { Get-ADUser -Identity $_.SID.Value -Properties LastLogonDate, PasswordLastSet, PasswordNeverExpires -ErrorAction SilentlyContinue } else { $null }
            [PSCustomObject]@{
                "Name" = $_.Name
                "Account" = $_.SamAccountName
                "Typ" = $_.objectClass
                "Mitgliedschaft" = if ($_.SID.Value -in $direct) { "Direkt" } else { "Über Gruppe" }
                "Enabled" = $user.Enabled
                "LastLogon" = $user.LastLogonDate
                "PasswordLastSet" = $user.PasswordLastSet
                "PwdNeverExpires" = $user.PasswordNeverExpires
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADComputers {
    try {
        $computers = Get-ADComputer -Filter * -Properties OperatingSystem, LastLogonDate -ErrorAction Stop | Select-Object Name, OperatingSystem, LastLogonDate, Enabled | Sort-Object LastLogonDate -Descending
        return $computers | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "OS" = $_.OperatingSystem; "LastLogon" = $_.LastLogonDate; "Enabled" = $_.Enabled} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADReplicationStatus {
    try {
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($dc in @(Get-ADDomainController -Filter * -ErrorAction Stop)) {
            try {
                foreach ($link in @(Get-ADReplicationPartnerMetadata -Target $dc.HostName -Partition * -PartnerType Inbound -ErrorAction Stop)) {
                    $data.Add([PSCustomObject]@{
                        "DC" = $dc.Name
                        "Partner" = if ($link.Partner) { (($link.Partner -split ',')[1] -replace '^CN=') } else { $null }
                        "Partition" = $link.Partition
                        "Letzter Erfolg" = $link.LastReplicationSuccess
                        "Letzter Versuch" = $link.LastReplicationAttempt
                        "Fehler in Folge" = $link.ConsecutiveReplicationFailures
                        "Ergebniscode" = $link.LastReplicationResult
                        "Bewertung" = if ($link.LastReplicationResult -ne 0 -or $link.ConsecutiveReplicationFailures -gt 0) { "Fehler" } elseif ($link.LastReplicationSuccess -lt (Get-Date).AddDays(-1)) { "Prüfen: älter als 24 h" } else { "OK" }
                    })
                }
            } catch {
                $data.Add([PSCustomObject]@{"DC" = $dc.Name; "Partner" = $null; "Partition" = $null; "Letzter Erfolg" = $null; "Letzter Versuch" = $null; "Fehler in Folge" = $null; "Ergebniscode" = $null; "Bewertung" = "Fehler: $($_.Exception.Message)"})
            }
        }
        if ($data.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Replikationspartner (einzelner Domänencontroller)"})
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADTrusts {
    try {
        return @(Get-ADTrust -Filter * -ErrorAction Stop) | ForEach-Object {
            [PSCustomObject]@{
                "Name" = $_.Name
                "Direction" = [string]$_.Direction
                "Type" = [string]$_.TrustType
                "Gesamtstruktur" = $_.ForestTransitive
                "Selektive Authentifizierung" = $_.SelectiveAuthentication
                # Bei Gesamtstruktur-Vertrauensstellungen filtert Windows immer; SIDFilteringQuarantined ist dort trotzdem False.
                # SIDFilteringForestAware (TREAT_AS_EXTERNAL) lockert die Filterung zugunsten des SID-Verlaufs.
                "SID-Filterung" = if ($_.IntraForest) { "Nicht erforderlich (gleiche Gesamtstruktur)" } elseif ($_.ForestTransitive) {
                    if ($_.SIDFilteringForestAware) { "Gelockert (SID-Verlauf erlaubt)" } else { "Aktiv (Standard)" }
                } elseif ($_.SIDFilteringQuarantined) { "Aktiv" } else { "Deaktiviert" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# DNS FUNCTIONS
# ============================================================================

function Get-DNSConfiguration {
    try {
        # Versuche Get-DnsServerSetting zuerst (besser als Get-DnsServer)
        # -All: ListeningIPAddress/RoundRobin sind nicht in allen Versionen Teil der Kurzausgabe
        $dnsSettings = Get-DnsServerSetting -All -ErrorAction SilentlyContinue -WarningAction SilentlyContinue
        
        if ($null -ne $dnsSettings) {
            # Logging-Einstellungen stehen nicht in DnsServerSetting, sondern in Get-DnsServerDiagnostics
            $dnsDiag = Get-DnsServerDiagnostics -ErrorAction SilentlyContinue
            $dnsRecursion = Get-DnsServerRecursion -ErrorAction SilentlyContinue
            $dnsCache = Get-DnsServerCache -ErrorAction SilentlyContinue
            $dnsForwarder = Get-DnsServerForwarder -ErrorAction SilentlyContinue -WarningAction SilentlyContinue
            $data = @(
                [ordered]@{"Setting" = "Listen Addresses"; "Value" = ($dnsSettings.ListeningIPAddress -join ", ")},
                [ordered]@{"Setting" = "Round Robin"; "Value" = if($dnsSettings.RoundRobin) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "DNSSEC Enabled"; "Value" = if($dnsSettings.EnableDnsSec) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Recursion"; "Value" = if($null -eq $dnsRecursion) {"Nicht ermittelbar"} elseif($dnsRecursion.Enable) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Cache Max TTL"; "Value" = [string]$dnsCache.MaxTtl},
                [ordered]@{"Setting" = "Forwarders"; "Value" = (@($dnsForwarder.IPAddress | Where-Object { $_ }) -join ", ")},
                [ordered]@{"Setting" = "Log Queries"; "Value" = if($dnsDiag.Queries) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Write to Log"; "Value" = if($dnsDiag.EnableLoggingToFile) {"Ja"} else {"Nein"}}
            )
            return $data | ForEach-Object { [PSCustomObject]$_ }
        } else {
            # Fallback: Get-DnsServer liefert ein Gesamtobjekt; die Werte stehen in den Unterobjekten
            # (ServerSetting, ServerRecursion, ServerCache, ServerDiagnostics, ServerForwarder)
            $dns = Get-DnsServer -ErrorAction Stop -WarningAction SilentlyContinue
            $setting = $dns.ServerSetting
            $data = @(
                [ordered]@{"Setting" = "Computer"; "Value" = $setting.ComputerName},
                [ordered]@{"Setting" = "Version"; "Value" = "$($setting.MajorVersion).$($setting.MinorVersion).$($setting.BuildNumber)"},
                [ordered]@{"Setting" = "Listen Addresses"; "Value" = ($setting.ListeningIPAddress -join ", ")},
                [ordered]@{"Setting" = "Round Robin"; "Value" = if($setting.RoundRobin) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "DNSSEC Enabled"; "Value" = if($setting.EnableDnsSec) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Recursion"; "Value" = if($dns.ServerRecursion.Enable) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Cache Max TTL"; "Value" = $dns.ServerCache.MaxTTL},
                [ordered]@{"Setting" = "Forwarders"; "Value" = ($dns.ServerForwarder.IPAddress -join ", ")},
                [ordered]@{"Setting" = "Log Queries"; "Value" = if($dns.ServerDiagnostics.Queries) {"Ja"} else {"Nein"}},
                [ordered]@{"Setting" = "Write to Log"; "Value" = if($dns.ServerDiagnostics.EnableLoggingToFile) {"Ja"} else {"Nein"}}
            )
            return $data | ForEach-Object { [PSCustomObject]$_ }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "DNS nicht verfügbar oder kein Zugriff: $($_.Exception.Message)"})
    }
}

function Get-DNSForwarders {
    try {
        $fwd = Get-DnsServerForwarder -ErrorAction Stop
        if ($null -ne $fwd.IPAddress) {
            return $fwd.IPAddress | ForEach-Object { [PSCustomObject]@{"Forwarder" = $_} }
        } else {
            return @([PSCustomObject]@{"Forwarder" = "Keine Forwarder konfiguriert"})
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DNSCache {
    try {
        $cache = Get-DnsServerCache -ErrorAction Stop
        return @([PSCustomObject]@{"CacheSize" = $cache.MaxKBSize; "MaxTTL" = $cache.MaxTTL; "MaxNegativeTTL" = $cache.MaxNegativeTTL})
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# DHCP FUNCTIONS
# ============================================================================

function Get-DHCPConfiguration {
    try {
        # Einstellungen des lokalen DHCP-Servers (autorisierte Server in AD liefert Get-DHCPServerAuthorization)
        $setting = Get-DhcpServerSetting -ErrorAction Stop
        $database = Get-DhcpServerDatabase -ErrorAction SilentlyContinue
        $version = Get-DhcpServerVersion -ErrorAction SilentlyContinue
        $data = @(
            [ordered]@{"Einstellung" = "Version"; "Wert" = if ($version) { "$($version.MajorVersion).$($version.MinorVersion)" } else { $null }},
            [ordered]@{"Einstellung" = "In AD autorisiert"; "Wert" = if ($setting.IsAuthorized) {"Ja"} else {"Nein"}},
            [ordered]@{"Einstellung" = "Domänenmitglied"; "Wert" = if ($setting.IsDomainJoined) {"Ja"} else {"Nein"}},
            [ordered]@{"Einstellung" = "Konflikterkennungsversuche"; "Wert" = $setting.ConflictDetectionAttempts},
            [ordered]@{"Einstellung" = "Dynamisches BOOTP"; "Wert" = if ($setting.DynamicBootp) {"Ja"} else {"Nein"}},
            [ordered]@{"Einstellung" = "Richtlinien aktiv"; "Wert" = if ($setting.ActivatePolicies) {"Ja"} else {"Nein"}},
            [ordered]@{"Einstellung" = "Datenbankdatei"; "Wert" = $database.FileName},
            [ordered]@{"Einstellung" = "Sicherungspfad"; "Wert" = $database.BackupPath},
            [ordered]@{"Einstellung" = "Sicherungsintervall (min)"; "Wert" = $database.BackupInterval},
            [ordered]@{"Einstellung" = "Bereinigungsintervall (min)"; "Wert" = $database.CleanupInterval},
            [ordered]@{"Einstellung" = "Überwachungsprotokoll"; "Wert" = if ($database.LoggingEnabled) {"Ja"} else {"Nein"}}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPv4Scopes {
    try {
        $scopes = Get-DhcpServerv4Scope -ErrorAction Stop | Select-Object ScopeId, Name, StartRange, EndRange, State
        return $scopes | ForEach-Object { [PSCustomObject]@{"ScopeID" = $_.ScopeId; "Name" = $_.Name; "Start" = $_.StartRange; "End" = $_.EndRange; "State" = $_.State} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPv6Scopes {
    try {
        $scopes = Get-DhcpServerv6Scope -ErrorAction Stop | Select-Object Prefix, Name, State
        return $scopes | ForEach-Object { [PSCustomObject]@{"Prefix" = $_.Prefix; "Name" = $_.Name; "State" = $_.State} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPReservations {
    try {
        $scopes = Get-DhcpServerv4Scope -ErrorAction Stop
        $reservations = [System.Collections.Generic.List[object]]::new()
        foreach ($scope in $scopes) {
            $reservations.AddRange(@(Get-DhcpServerv4Reservation -ScopeId $scope.ScopeId -ErrorAction SilentlyContinue))
        }
        return $reservations | ForEach-Object { [PSCustomObject]@{"ScopeID" = $_.ScopeId; "IP" = $_.IPAddress; "Name" = $_.Name; "MAC" = $_.ClientId; "Type" = $_.Type} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# IIS FUNCTIONS
# ============================================================================

function Get-IISAppPools {
    try {
        Import-Module WebAdministration -ErrorAction Stop
        $pools = Get-ChildItem IIS:\AppPools -ErrorAction Stop | Select-Object Name, State, ManagedRuntimeVersion, @{Name="Identity"; Expression={ if ([string]$_.processModel.identityType -eq "SpecificUser") { $_.processModel.userName } else { [string]$_.processModel.identityType } }}
        return $pools | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "State" = $_.State; "Runtime" = $_.ManagedRuntimeVersion; "Identity" = $_.Identity} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "IIS: " + $_.Exception.Message})
    }
}

function Get-IISBindings {
    try {
        Import-Module WebAdministration -ErrorAction Stop
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($site in @(Get-ChildItem IIS:\Sites -ErrorAction Stop)) {
            foreach ($binding in @($site.Bindings.Collection)) {
                $thumbprint = [string]$binding.certificateHash
                $cert = if ($thumbprint) { Get-ChildItem -Path "Cert:\LocalMachine\$($binding.certificateStoreName)" -ErrorAction SilentlyContinue | Where-Object { $_.Thumbprint -eq $thumbprint } | Select-Object -First 1 } else { $null }
                $data.Add([PSCustomObject]@{
                    "Site" = $site.Name
                    "Protocol" = $binding.protocol
                    "Binding" = $binding.bindingInformation
                    "Zertifikat" = $cert.Subject
                    "GültigBis" = $cert.NotAfter
                    "Thumbprint" = $thumbprint
                })
            }
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = "IIS: " + $_.Exception.Message})
    }
}

# ============================================================================
# RDS FUNCTIONS
# ============================================================================

function Get-RDSSessionHosts {
    try {
        # -CollectionName ist Pflichtparameter (ohne ihn blockiert eine Eingabeaufforderung)
        $hosts = Get-RDSessionCollection -ErrorAction Stop | ForEach-Object { Get-RDSessionHost -CollectionName $_.CollectionName -ErrorAction Stop } | Select-Object SessionHost, NewConnectionAllowed
        return $hosts | ForEach-Object { [PSCustomObject]@{"Host" = $_.SessionHost; "NewConnections" = $_.NewConnectionAllowed} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "RDS: " + $_.Exception.Message})
    }
}

function Get-RDSActiveLicensing {
    try {
        # Get-RDLicenseConfiguration liefert nur Modus und Lizenzserver (keine Zähler) und setzt einen Connection Broker voraus
        $mode = "n/a"
        $licenseServers = @()
        try {
            $licensing = Get-RDLicenseConfiguration -ErrorAction Stop
            $mode = [string]$licensing.Mode
            $licenseServers = @($licensing.LicenseServer | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        } catch { Write-Verbose "Kein Connection Broker: $($_.Exception.Message)" }
        if ($licenseServers.Count -eq 0) { $licenseServers = @($env:COMPUTERNAME) }

        # Ausgestellte Lizenzen aus Win32_TSLicenseKeyPack des Lizenzservers (IssuedLicenses bzw. Total - Available)
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($server in $licenseServers) {
            try {
                $cimParams = @{ ClassName = "Win32_TSLicenseKeyPack"; ErrorAction = "Stop" }
                if ($server -notin @($env:COMPUTERNAME, "localhost", ".") -and $server -notlike "$($env:COMPUTERNAME).*") { $cimParams["ComputerName"] = $server }
                $keyPacks = @(Get-CimInstance @cimParams)
                if ($keyPacks.Count -eq 0) {
                    $data.Add([PSCustomObject]@{"Mode" = $mode; "LicenseServer" = $server; "Product" = "Keine Lizenzpakete installiert"; "Type" = $null; "TotalLicenses" = 0; "IssuedLicenses" = 0; "AvailableLicenses" = 0})
                    continue
                }
                foreach ($kp in $keyPacks) {
                    $issued = $kp.IssuedLicenses
                    if ($null -eq $issued) { $issued = [int64]$kp.TotalLicenses - [int64]$kp.AvailableLicenses }
                    $data.Add([PSCustomObject]@{
                        "Mode" = $mode
                        "LicenseServer" = $server
                        "Product" = $kp.ProductVersion
                        "Type" = $kp.TypeAndModel
                        "TotalLicenses" = $kp.TotalLicenses
                        "IssuedLicenses" = $issued
                        "AvailableLicenses" = $kp.AvailableLicenses
                    })
                }
            } catch {
                $data.Add([PSCustomObject]@{"Mode" = $mode; "LicenseServer" = $server; "Product" = "Fehler: $($_.Exception.Message)"; "Type" = $null; "TotalLicenses" = $null; "IssuedLicenses" = $null; "AvailableLicenses" = $null})
            }
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = "RDS: " + $_.Exception.Message})
    }
}

# ============================================================================
# DFS FUNCTIONS
# ============================================================================

function Get-DFSNamespaces {
    try {
        $namespaces = Get-DfsnRoot -ErrorAction Stop | Select-Object Path, Type, State
        return $namespaces | ForEach-Object { [PSCustomObject]@{"Path" = $_.Path; "Type" = $_.Type; "State" = $_.State} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DFSReplicationGroups {
    try {
        $groups = Get-DfsReplicationGroup -ErrorAction Stop | Select-Object GroupName, State, Description
        return $groups | ForEach-Object { [PSCustomObject]@{"Name" = $_.GroupName; "State" = $_.State; "Description" = $_.Description} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# PRINT SERVER FUNCTIONS
# ============================================================================

function Get-PrintServers {
    try {
        $printers = Get-Printer -ErrorAction Stop | Select-Object Name, DriverName, Shared, Published
        return $printers | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Driver" = $_.DriverName; "Shared" = $_.Shared; "Published" = $_.Published} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-PrinterDrivers {
    try {
        $drivers = Get-PrinterDriver -ErrorAction Stop | Select-Object Name, Manufacturer, DriverVersion
        return $drivers | ForEach-Object {
            # DriverVersion ist eine 64-Bit-Zahl mit vier 16-Bit-Teilen (Hauptversion bis Revision)
            $number = [uint64]0
            $version = if ([uint64]::TryParse([string]$_.DriverVersion, [ref]$number) -and $number -gt 0) {
                @(foreach ($shift in 48, 32, 16, 0) { ($number -shr $shift) -band 0xFFFF }) -join '.'
            } else { [string]$_.DriverVersion }
            [PSCustomObject]@{"Name" = $_.Name; "Vendor" = $_.Manufacturer; "Version" = $version}
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# WSUS FUNCTIONS
# ============================================================================

function Get-WSUSConfiguration {
    try {
        $wsus = Get-WsusServer -ErrorAction Stop | Select-Object Name, PortNumber, ServerProtocolVersion
        return @([PSCustomObject]@{"Name" = $wsus.Name; "Port" = $wsus.PortNumber; "Protocol" = $wsus.ServerProtocolVersion})
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-WSUSComputerTargetGroups {
    try {
        $server = Get-WsusServer -ErrorAction Stop
        $groups = $server.GetComputerTargetGroups() | Select-Object Name
        return $groups | ForEach-Object { [PSCustomObject]@{"Group" = $_.Name} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-WSUSUpdates {
    param([int]$MaxResults = 200)
    try {
        $server = Get-WsusServer -ErrorAction Stop
        # Nur relevante Updates laden: nicht abgelehnt und von mindestens einem Computer benötigt
        # (GetUpdates() ohne Scope lädt den kompletten Katalog – auf großen WSUS-Servern Zehntausende Objekte)
        $scope = New-Object Microsoft.UpdateServices.Administration.UpdateScope
        $scope.ApprovedStates = [Microsoft.UpdateServices.Administration.ApprovedStates]::NotApproved -bor
            [Microsoft.UpdateServices.Administration.ApprovedStates]::LatestRevisionApproved -bor
            [Microsoft.UpdateServices.Administration.ApprovedStates]::HasStaleUpdateApprovals
        $scope.IncludedInstallationStates = [Microsoft.UpdateServices.Administration.UpdateInstallationStates]::NotInstalled -bor
            [Microsoft.UpdateServices.Administration.UpdateInstallationStates]::Downloaded -bor
            [Microsoft.UpdateServices.Administration.UpdateInstallationStates]::Failed -bor
            [Microsoft.UpdateServices.Administration.UpdateInstallationStates]::InstalledPendingReboot

        $total = $server.GetUpdateCount($scope)
        if ($total -eq 0) {
            return @([PSCustomObject]@{"Title" = "Keine benötigten, nicht abgelehnten Updates gefunden"; "KB" = $null; "Classification" = $null; "Approved" = $null; "Arrival" = $null})
        }
        $updates = $server.GetUpdates($scope) | Sort-Object ArrivalDate -Descending | Select-Object -First $MaxResults
        $result = [System.Collections.Generic.List[object]]::new()
        $result.AddRange(@($updates | ForEach-Object {
            [PSCustomObject]@{
                "Title" = $_.Title
                "KB" = (@($_.KnowledgebaseArticles) | ForEach-Object { "KB$_" }) -join ", "
                "Classification" = $_.UpdateClassificationTitle
                "Approved" = $_.IsApproved
                "Arrival" = $_.ArrivalDate
            }
        }))
        if ($total -gt $result.Count) {
            $result.Add([PSCustomObject]@{"Title" = "… $($result.Count) von $total benötigten Updates angezeigt (neueste zuerst)"; "KB" = $null; "Classification" = $null; "Approved" = $null; "Arrival" = $null})
        }
        return $result
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# HYPER-V FUNCTIONS
# ============================================================================

function Get-HyperVVirtualMachines {
    try {
        $vms = Get-VM -ErrorAction Stop | Select-Object Name, State, MemoryAssigned, ProcessorCount
        return $vms | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "State" = $_.State; "RAM GB" = [Math]::Round($_.MemoryAssigned / 1GB, 2); "CPUs" = $_.ProcessorCount} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-HyperVSwitches {
    try {
        $switches = Get-VMSwitch -ErrorAction Stop | Select-Object Name, SwitchType, NetAdapterInterfaceDescription
        return $switches | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Type" = $_.SwitchType; "Adapter" = $_.NetAdapterInterfaceDescription} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-HyperVSnapshots {
    try {
        $snapshots = Get-VM -ErrorAction Stop | Get-VMSnapshot -ErrorAction Stop | Select-Object VMName, Name, CreationTime
        return $snapshots | ForEach-Object { [PSCustomObject]@{"VM" = $_.VMName; "Snapshot" = $_.Name; "Created" = $_.CreationTime} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# NRAS / NPS FUNCTIONS
# ============================================================================

function Get-NPASConfiguration {
    try {
        # NPS-Konfiguration (Dienst, Netzwerk- und Verbindungsanforderungsrichtlinien) – RADIUS-Clients liefert Get-NASClients
        $service = Get-Service -Name IAS -ErrorAction SilentlyContinue
        if ($null -eq $service) {
            return @([PSCustomObject]@{"Bereich" = "Dienst"; "Richtlinie" = $null; "Eigenschaft" = "Network Policy Server (IAS)"; "Wert" = "Nicht installiert"})
        }

        $data = New-Object System.Collections.Generic.List[Object]
        $data.Add([PSCustomObject]@{"Bereich" = "Dienst"; "Richtlinie" = $null; "Eigenschaft" = "Status"; "Wert" = [string]$service.Status})
        $data.Add([PSCustomObject]@{"Bereich" = "Dienst"; "Richtlinie" = $null; "Eigenschaft" = "Starttyp"; "Wert" = [string]$service.StartType})
        $radiusClients = @(Get-NpsRadiusClient -ErrorAction SilentlyContinue)
        $data.Add([PSCustomObject]@{"Bereich" = "RADIUS"; "Richtlinie" = $null; "Eigenschaft" = "Anzahl RADIUS-Clients"; "Wert" = $radiusClients.Count})

        # netsh-Ausgabe ist sprachabhängig: "Schlüssel = Wert"-Zeilen werden generisch übernommen; ein neuer
        # Richtlinienblock beginnt jeweils mit dem ersten Schlüssel des ersten Blocks (z.B. "Name")
        $sections = @(
            @{ Label = "Netzwerkrichtlinie"; Args = @("nps", "show", "np") },
            @{ Label = "Verbindungsanforderungsrichtlinie"; Args = @("nps", "show", "crp") }
        )
        foreach ($section in $sections) {
            $netshArgs = $section.Args
            $output = & netsh.exe @netshArgs 2>&1
            if ($LASTEXITCODE -ne 0) {
                $data.Add([PSCustomObject]@{"Bereich" = $section.Label; "Richtlinie" = $null; "Eigenschaft" = "Fehler"; "Wert" = (($output | Out-String).Trim())})
                continue
            }
            $firstKey = $null
            $policyName = $null
            foreach ($line in $output) {
                if ([string]$line -notmatch '^\s*([^=]+?)\s*=\s*(.*?)\s*$') { continue }
                $key = $Matches[1]
                $value = $Matches[2]
                if ($null -eq $firstKey) { $firstKey = $key }
                if ($key -eq $firstKey) { $policyName = $value }
                $data.Add([PSCustomObject]@{"Bereich" = $section.Label; "Richtlinie" = $policyName; "Eigenschaft" = $key; "Wert" = $value})
            }
            if ($null -eq $firstKey) {
                $data.Add([PSCustomObject]@{"Bereich" = $section.Label; "Richtlinie" = $null; "Eigenschaft" = "Information"; "Wert" = "Keine Richtlinien gefunden"})
            }
        }
        return $data.ToArray()
    } catch {
        return @([PSCustomObject]@{"Fehler" = "NPS: " + $_.Exception.Message})
    }
}

function Get-NASClients {
    try {
        $nasclients = Get-NpsRadiusClient -ErrorAction Stop | Select-Object Name, Address
        return $nasclients | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "IP" = $_.Address} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# KMS FUNCTIONS
# ============================================================================

function Get-KMSConfiguration {
    try {
        $kms = Get-CimInstance -ClassName SoftwareLicensingService -ErrorAction Stop
        return @([PSCustomObject]@{"KMSHost" = if ($kms.IsKeyManagementServiceMachine -eq 1) {"Ja"} else {"Nein"}; "Version" = $kms.Version; "VLActivationInterval" = $kms.VLActivationInterval})
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# WDS FUNCTIONS
# ============================================================================

function Get-WDSConfiguration {
    try {
        $service = Get-Service -Name WDSServer -ErrorAction SilentlyContinue
        if ($null -eq $service) {
            return @([PSCustomObject]@{"Information" = "Windows-Bereitstellungsdienste (WDS) nicht installiert"})
        }
        $root = Get-WDSRootPath
        return @(
            [PSCustomObject]@{"Einstellung" = "Dienststatus"; "Wert" = [string]$service.Status},
            [PSCustomObject]@{"Einstellung" = "Starttyp"; "Wert" = [string]$service.StartType},
            [PSCustomObject]@{"Einstellung" = "Stammordner"; "Wert" = $root},
            [PSCustomObject]@{"Einstellung" = "Stammordner vorhanden"; "Wert" = if (Test-Path -LiteralPath $root) {"Ja"} else {"Nein"}}
        )
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# Ermittelt den konfigurierten WDS-Stammordner (RemoteInstall) aus der Registry, Fallback: C:\RemoteInstall
function Get-WDSRootPath {
    $root = $null
    try {
        $root = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\WDSServer\Providers\WDSTFTP" -Name "RootFolder" -ErrorAction Stop).RootFolder
    } catch { Write-Verbose "WDS-Stammordner nicht konfiguriert: $($_.Exception.Message)" }
    if ([string]::IsNullOrWhiteSpace($root)) { $root = "C:\RemoteInstall" }
    return $root
}

function Get-WDSBootImages {
    try {
        $wdsPath = Join-Path (Get-WDSRootPath) "Boot"
        if (Test-Path -LiteralPath $wdsPath) {
            # Images liegen in Unterordnern (z.B. Boot\x64\Images)
            $images = Get-ChildItem -Path $wdsPath -Filter "*.wim" -Recurse -ErrorAction SilentlyContinue
            return $images | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Size MB" = [Math]::Round($_.Length / 1MB, 2)} }
        } else {
            return @([PSCustomObject]@{"Info" = "WDS Boot Images Pfad nicht gefunden"})
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-WDSInstallImages {
    try {
        $wdsPath = Join-Path (Get-WDSRootPath) "Images"
        if (Test-Path -LiteralPath $wdsPath) {
            # Images liegen in Bildgruppen-Unterordnern
            $images = Get-ChildItem -Path $wdsPath -Filter "*.wim" -Recurse -ErrorAction SilentlyContinue
            return $images | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Size MB" = [Math]::Round($_.Length / 1MB, 2)} }
        } else {
            return @([PSCustomObject]@{"Info" = "WDS Install Images Pfad nicht gefunden"})
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# FILE SERVICES & SMB FUNCTIONS
# ============================================================================

function Get-FileSharePermissions {
    try {
        $perms = [System.Collections.Generic.List[object]]::new()
        # Jeder, Authentifizierte Benutzer, Benutzer, Gäste, Anonym, Domänen-Benutzer/-Gäste
        $broadSids = '^(S-1-1-0|S-1-5-7|S-1-5-11|S-1-5-32-54[56]|S-1-5-21-.+-51[34])$'
        foreach ($share in @(Get-SmbShare -ErrorAction Stop)) {
            foreach ($entry in @(Get-SmbShareAccess -Name $share.Name -ErrorAction SilentlyContinue)) {
                $sid = try { ([System.Security.Principal.NTAccount]$entry.AccountName).Translate([System.Security.Principal.SecurityIdentifier]).Value } catch { [string]$entry.AccountName }
                $isBroad = $sid -match $broadSids -and [string]$entry.AccessControlType -eq 'Allow'
                $perms.Add([PSCustomObject]@{
                    "Share" = $entry.Name
                    "Path" = $share.Path
                    "Account" = $entry.AccountName
                    "Typ" = [string]$entry.AccessControlType
                    "Access" = [string]$entry.AccessRight
                    "Bewertung" = if ($isBroad -and [string]$entry.AccessRight -in @('Full', 'Change')) { "Prüfen: Schreibzugriff für alle (NTFS-Rechte entscheiden)" } else { "OK" }
                })
            }
        }
        return $perms | Sort-Object @{ Expression = { $_.Bewertung -eq 'OK' } }, Share
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-FileServerQuotas {
    try {
        return @(Get-FsrmQuota -ErrorAction Stop) | ForEach-Object {
            [PSCustomObject]@{
                "Path" = $_.Path
                "Size MB" = [Math]::Round($_.Size / 1MB, 2)
                "Usage MB" = [Math]::Round($_.Usage / 1MB, 2)
                "Usage %" = if ($_.Size -gt 0) { [Math]::Round(100 * $_.Usage / $_.Size, 1) } else { $null }
                "SoftLimit" = $_.SoftLimit
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ShadowCopies {
    try {
        $shadows = @(Get-CimInstance -ClassName Win32_ShadowCopy -ErrorAction Stop)
        if ($shadows.Count -eq 0) { return @([PSCustomObject]@{"Information" = "Keine Schattenkopien vorhanden"}) }
        # VolumeName ist ein Gerätepfad (\\?\Volume{GUID}\) - Laufwerksbuchstabe bzw. Bereitstellungspfad aus Win32_Volume
        $volumes = @{}
        foreach ($volume in @(Get-CimInstance -ClassName Win32_Volume -ErrorAction SilentlyContinue)) { $volumes[[string]$volume.DeviceID] = [string]$volume.Name }
        return $shadows | Sort-Object InstallDate -Descending | ForEach-Object {
            $name = [string]$_.VolumeName
            [PSCustomObject]@{"Volume" = if ($volumes[$name]) { $volumes[$name] } else { $name }; "Date" = $_.InstallDate; "ID" = $_.ID}
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# EXTENDED AD FUNCTIONS
# ============================================================================

function Get-ADDomainControllerExtended {
    try {
        $dcs = Get-ADDomainController -Filter * -ErrorAction Stop
        if ($null -eq $dcs) {
            return @([PSCustomObject]@{"Information" = "Keine Domain Controller gefunden"})
        }
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($dc in $dcs) {
            $data.Add([ordered]@{
                "Name" = $dc.Name
                "Site" = $dc.Site
                "OS" = $dc.OperatingSystem
                "GC" = if($dc.IsGlobalCatalog) {"Ja"} else {"Nein"}
                "RODC" = if($dc.IsReadOnly) {"Ja"} else {"Nein"}
                "IPv4" = $dc.IPv4Address
            })
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADGroupPolicySummary {
    try {
        return @(Get-GPO -All -ErrorAction Stop | Sort-Object ModificationTime -Descending) | ForEach-Object {
            [PSCustomObject]@{"Name" = $_.DisplayName; "Status" = [string]$_.GpoStatus; "Created" = $_.CreationTime; "Modified" = $_.ModificationTime; "Owner" = $_.Owner}
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADClusterInformation {
    try {
        $cluster = Get-Cluster -ErrorAction Stop
        $nodes = Get-ClusterNode -ErrorAction Stop | Select-Object Name, State
        return $nodes | ForEach-Object { [PSCustomObject]@{"Node" = $_.Name; "State" = $_.State; "Cluster" = $cluster.Name} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "Failover Clustering: " + $_.Exception.Message})
    }
}

# ============================================================================
# EXTENDED AD FUNCTIONS (ADDITIONAL)
# ============================================================================

function Get-ADUserAccounts {
    param([int]$StaleDays = 90)
    try {
        # Benutzerkonten-Übersicht (Kennzahlen statt Vollliste – bleibt auch in großen Domänen übersichtlich)
        $users = @(Get-ADUser -Filter * -Properties Enabled, LockedOut, PasswordNeverExpires, PasswordExpired, PasswordNotRequired, LastLogonDate -ErrorAction Stop)
        $cutoff = (Get-Date).AddDays(-$StaleDays)
        $enabled = @($users | Where-Object { $_.Enabled })
        $data = @(
            [ordered]@{"Kennzahl" = "Benutzerkonten gesamt"; "Anzahl" = $users.Count},
            [ordered]@{"Kennzahl" = "Aktiviert"; "Anzahl" = $enabled.Count},
            [ordered]@{"Kennzahl" = "Deaktiviert"; "Anzahl" = @($users | Where-Object { -not $_.Enabled }).Count},
            [ordered]@{"Kennzahl" = "Gesperrt"; "Anzahl" = @($users | Where-Object { $_.LockedOut }).Count},
            [ordered]@{"Kennzahl" = "Kennwort läuft nie ab (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $_.PasswordNeverExpires }).Count},
            [ordered]@{"Kennzahl" = "Kennwort abgelaufen (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $_.PasswordExpired }).Count},
            [ordered]@{"Kennzahl" = "Kein Kennwort erforderlich (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $_.PasswordNotRequired }).Count},
            [ordered]@{"Kennzahl" = "Nie angemeldet (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $null -eq $_.LastLogonDate }).Count},
            [ordered]@{"Kennzahl" = "Inaktiv > $StaleDays Tage (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $null -ne $_.LastLogonDate -and $_.LastLogonDate -lt $cutoff }).Count}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADFSMORoles {
    try {
        $domain = Get-ADDomain -ErrorAction Stop
        $forest = Get-ADForest -ErrorAction Stop
        $data = @(
            [ordered]@{"FSMO-Rolle" = "PDC Emulator"; "Inhaber" = $domain.PDCEmulator},
            [ordered]@{"FSMO-Rolle" = "RID Master"; "Inhaber" = $domain.RIDMaster},
            [ordered]@{"FSMO-Rolle" = "Infrastructure Master"; "Inhaber" = $domain.InfrastructureMaster},
            [ordered]@{"FSMO-Rolle" = "Schema Master"; "Inhaber" = $forest.SchemaMaster},
            [ordered]@{"FSMO-Rolle" = "Domain Naming Master"; "Inhaber" = $forest.DomainNamingMaster}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADGroupAccounts {
    param([int]$MaxResults = 5000)
    try {
        $groups = @(Get-ADGroup -Filter * -Properties Description -ErrorAction Stop | Sort-Object Name | Select-Object -First $MaxResults)
        if ($groups.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Gruppen gefunden"})
        }
        return $groups | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Scope" = $_.GroupScope; "Category" = $_.GroupCategory; "Description" = $_.Description} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADServiceAccounts {
    try {
        $accounts = @(Get-ADServiceAccount -Filter * -Properties Enabled, LastLogonDate, PrincipalsAllowedToRetrieveManagedPassword -ErrorAction Stop | Sort-Object Name)
        if ($accounts.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine verwalteten Dienstkonten (MSA/gMSA) gefunden"})
        }
        return $accounts | ForEach-Object {
            [PSCustomObject]@{
                "Name" = $_.Name
                "Typ" = if ($_.ObjectClass -eq "msDS-GroupManagedServiceAccount") {"gMSA"} elseif ($_.ObjectClass -eq "msDS-DelegatedManagedServiceAccount") {"dMSA"} else {"MSA"}
                "Enabled" = $_.Enabled
                "LastLogon" = $_.LastLogonDate
                "PasswordRetrievalAllowed" = (@($_.PrincipalsAllowedToRetrieveManagedPassword) | ForEach-Object { ($_ -split ',')[0] -replace '^CN=', '' }) -join ", "
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADComputerAccounts {
    param([int]$StaleDays = 90)
    try {
        $computers = @(Get-ADComputer -Filter * -Properties Enabled, LastLogonDate, OperatingSystem -ErrorAction Stop)
        $cutoff = (Get-Date).AddDays(-$StaleDays)
        $enabled = @($computers | Where-Object { $_.Enabled })
        $data = [System.Collections.Generic.List[object]]::new()
        $data.AddRange(@(
            [ordered]@{"Kennzahl" = "Computerkonten gesamt"; "Anzahl" = $computers.Count},
            [ordered]@{"Kennzahl" = "Aktiviert"; "Anzahl" = $enabled.Count},
            [ordered]@{"Kennzahl" = "Deaktiviert"; "Anzahl" = @($computers | Where-Object { -not $_.Enabled }).Count},
            [ordered]@{"Kennzahl" = "Nie angemeldet (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $null -eq $_.LastLogonDate }).Count},
            [ordered]@{"Kennzahl" = "Inaktiv > $StaleDays Tage (aktiviert)"; "Anzahl" = @($enabled | Where-Object { $null -ne $_.LastLogonDate -and $_.LastLogonDate -lt $cutoff }).Count}
        ))
        foreach ($os in ($enabled | Group-Object { if ([string]::IsNullOrWhiteSpace($_.OperatingSystem)) { "(unbekannt)" } else { $_.OperatingSystem } } | Sort-Object Count -Descending)) {
            $data.Add([ordered]@{"Kennzahl" = "Betriebssystem: $($os.Name)"; "Anzahl" = $os.Count})
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADPasswordPolicy {
    try {
        $policy = Get-ADDefaultDomainPasswordPolicy -ErrorAction Stop
        $data = [System.Collections.Generic.List[object]]::new()
        $add = {
            param($Setting, $Value, $Rating)
            $data.Add([ordered]@{"Richtlinie" = "Default Domain Policy"; "Einstellung" = $Setting; "Wert" = [string]$Value; "Bewertung" = $Rating})
        }
        # 0 bedeutet beim Kennwortalter "läuft nie ab", bei der Sperrdauer "bis zur Entsperrung durch einen Administrator"
        $locks = $policy.LockoutThreshold -gt 0
        & $add "Minimale Kennwortlänge" $policy.MinPasswordLength $(if ($policy.MinPasswordLength -lt 8) { "Risiko" } elseif ($policy.MinPasswordLength -lt 14) { "Prüfen" } else { "OK" })
        & $add "Komplexität erforderlich" $(if ($policy.ComplexityEnabled) {"Ja"} else {"Nein"}) $(if ($policy.ComplexityEnabled) { "OK" } else { "Prüfen" })
        & $add "Maximales Kennwortalter" $(if ($policy.MaxPasswordAge.TotalDays -eq 0) { "Läuft nie ab" } else { "$([int]$policy.MaxPasswordAge.TotalDays) Tage" }) $(if ($policy.MaxPasswordAge.TotalDays -eq 0) { "Prüfen" } else { "OK" })
        & $add "Minimales Kennwortalter" "$([int]$policy.MinPasswordAge.TotalDays) Tage" $(if ($policy.MinPasswordAge.TotalDays -ge 1) { "OK" } else { "Prüfen" })
        & $add "Kennwortchronik" $policy.PasswordHistoryCount $(if ($policy.PasswordHistoryCount -ge 24) { "OK" } else { "Prüfen" })
        & $add "Umkehrbare Verschlüsselung" $(if ($policy.ReversibleEncryptionEnabled) {"Ja"} else {"Nein"}) $(if ($policy.ReversibleEncryptionEnabled) { "Risiko" } else { "OK" })
        & $add "Kontosperrungsschwelle" $(if ($locks) { $policy.LockoutThreshold } else { "0 (keine Sperrung)" }) $(if (-not $locks) { "Risiko" } elseif ($policy.LockoutThreshold -gt 10) { "Prüfen" } else { "OK" })
        & $add "Kontosperrdauer" $(if (-not $locks) { "Nicht wirksam" } elseif ($policy.LockoutDuration.TotalMinutes -eq 0) { "Bis zur Entsperrung durch einen Administrator" } else { "$([int]$policy.LockoutDuration.TotalMinutes) Minuten" }) "Info"
        & $add "Zurücksetzen des Sperrzählers nach" $(if ($locks) { "$([int]$policy.LockoutObservationWindow.TotalMinutes) Minuten" } else { "Nicht wirksam" }) "Info"
        # Fein abgestimmte Kennwortrichtlinien (FGPP)
        foreach ($fgpp in @(Get-ADFineGrainedPasswordPolicy -Filter * -ErrorAction SilentlyContinue | Sort-Object Precedence)) {
            $data.Add([ordered]@{"Richtlinie" = "FGPP: $($fgpp.Name)"; "Einstellung" = "Priorität / Min. Länge / Komplexität / Sperrschwelle"; "Wert" = "$($fgpp.Precedence) / $($fgpp.MinPasswordLength) / $($fgpp.ComplexityEnabled) / $($fgpp.LockoutThreshold)"; "Bewertung" = if ($fgpp.ReversibleEncryptionEnabled) { "Risiko" } elseif ($fgpp.MinPasswordLength -lt 14) { "Prüfen" } else { "OK" }})
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADReplicationSites {
    try {
        $sites = @(Get-ADReplicationSite -Filter * -Properties Description -ErrorAction Stop | Sort-Object Name)
        if ($sites.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Standorte gefunden"})
        }
        $subnets = @(Get-ADReplicationSubnet -Filter * -ErrorAction SilentlyContinue)
        $dcs = @(Get-ADDomainController -Filter * -ErrorAction SilentlyContinue)
        return $sites | ForEach-Object {
            $site = $_
            $siteSubnets = @($subnets | Where-Object { $_.Site -eq $site.DistinguishedName })
            $siteDcs = @($dcs | Where-Object { $_.Site -eq $site.Name })
            [PSCustomObject]@{
                "Site" = $site.Name
                "Description" = $site.Description
                "Subnets" = ($siteSubnets.Name -join ", ")
                "DC_Count" = $siteDcs.Count
                "DCs" = ($siteDcs.Name -join ", ")
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADReplicationSubnets {
    try {
        $subnets = @(Get-ADReplicationSubnet -Filter * -Properties Description, Location -ErrorAction Stop | Sort-Object Name)
        if ($subnets.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Subnetze definiert"})
        }
        return $subnets | ForEach-Object {
            [PSCustomObject]@{
                "Subnet" = $_.Name
                "Site" = if ($_.Site) { ($_.Site -split ',')[0] -replace '^CN=', '' } else { "(kein Standort)" }
                "Location" = $_.Location
                "Description" = $_.Description
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADReplicationSiteLinks {
    try {
        $links = @(Get-ADReplicationSiteLink -Filter * -Properties Cost, ReplicationFrequencyInMinutes, SitesIncluded, Description -ErrorAction Stop | Sort-Object Name)
        if ($links.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Standortverknüpfungen gefunden"})
        }
        return $links | ForEach-Object {
            [PSCustomObject]@{
                "SiteLink" = $_.Name
                "Cost" = $_.Cost
                "Interval min" = $_.ReplicationFrequencyInMinutes
                "Sites" = (@($_.SitesIncluded) | ForEach-Object { ($_ -split ',')[0] -replace '^CN=', '' }) -join ", "
                "Description" = $_.Description
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADOptionalFeatures {
    try {
        $features = Get-ADOptionalFeature -Filter * -ErrorAction Stop | Select-Object Name, @{Name='Status';Expression={if($_.EnabledScopes.Count -gt 0) {"Enabled"} else {"Disabled"}}} | Sort-Object Name
        if ($null -eq $features) {
            return @([PSCustomObject]@{"Information" = "Keine optionalen Features gefunden"})
        }
        return $features | ForEach-Object { [PSCustomObject]@{"Feature" = $_.Name; "Status" = $_.Status} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ADDCServiceHealth {
    try {
        $dcs = Get-ADDomainController -Filter * -ErrorAction Stop
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($dc in $dcs) {
            $states = [System.Collections.Generic.List[object]]::new()
            $reachable = $true
            $stopped = $false
            foreach ($svcName in @("NTDS", "Netlogon", "KDC", "DFSR", "W32Time", "ADWS", "DNS")) {
                try {
                    $svc = Get-Service -Name $svcName -ComputerName $dc.HostName -ErrorAction Stop
                    $states.Add("$($svcName):$($svc.Status)")
                    if ([string]$svc.Status -ne 'Running') { $stopped = $true }
                } catch [Microsoft.PowerShell.Commands.ServiceCommandException] {
                    # Dienst auf diesem DC nicht vorhanden (z.B. DNS nicht installiert)
                    $states.Add("$($svcName):n/a")
                } catch {
                    $reachable = $false
                    break
                }
            }
            $data.Add([ordered]@{
                "DC" = $dc.Name
                "Reachable" = if ($reachable) {"Yes"} else {"No"}
                "Services" = if ($reachable) { $states -join ", " } else { "Unable to check" }
                "Bewertung" = if (-not $reachable) { "Prüfen" } elseif ($stopped) { "Risiko" } else { "OK" }
            })
        }
        if ($data.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine DC-Gesundheitsdaten verfügbar"})
        }
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# EXTENDED DNS FUNCTIONS (ADDITIONAL)
# ============================================================================

function Get-DNSResourceRecords {
    param([int]$MaxPerZone = 2000)
    try {
        $zones = @(Get-DnsServerZone -ErrorAction Stop | Where-Object { -not $_.IsAutoCreated -and $_.ZoneName -ne "TrustAnchors" })
        $records = [System.Collections.Generic.List[object]]::new()
        foreach ($zone in $zones) {
            $zoneRecords = @(Get-DnsServerResourceRecord -ZoneName $zone.ZoneName -ErrorAction SilentlyContinue | Select-Object -First ($MaxPerZone + 1))
            if ($zoneRecords.Count -gt $MaxPerZone) {
                $records.Add([PSCustomObject]@{"Zone" = $zone.ZoneName; "Name" = "… nur die ersten $MaxPerZone Einträge angezeigt"; "Type" = $null; "TTL" = $null; "Data" = $null})
                $zoneRecords = $zoneRecords[0..($MaxPerZone - 1)]
            }
            foreach ($rr in $zoneRecords) {
                # RecordData ist je Typ unterschiedlich (IPv4Address, HostNameAlias, NameServer, ...) – generisch ausgeben
                $rrData = @($rr.RecordData.CimInstanceProperties | Where-Object { $null -ne $_.Value -and "$($_.Value)" -ne "" } | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join "; "
                $records.Add([PSCustomObject]@{"Zone" = $zone.ZoneName; "Name" = $rr.HostName; "Type" = $rr.RecordType; "TTL" = [string]$rr.TimeToLive; "Data" = $rrData})
            }
        }
        if ($records.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine DNS-Ressourcen-Einträge gefunden"})
        }
        return $records
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DNSServerStatistics {
    try {
        # Modulqualifiziert aufrufen – der Funktionsname verdeckt sonst das gleichnamige Cmdlet (Endlosrekursion)
        $stats = DnsServer\Get-DnsServerStatistics -ErrorAction Stop -WarningAction SilentlyContinue
        if ($null -eq $stats) {
            return @([PSCustomObject]@{"Information" = "Keine DNS-Statistiken verfügbar"})
        }
        # Statistiken stehen in Unterobjekten (TimeStatistics, QueryStatistics, ...); deren Eigenschaften generisch auflisten
        $data = [System.Collections.Generic.List[object]]::new()
        foreach ($section in @("TimeStatistics", "QueryStatistics", "RecursionStatistics", "ErrorStatistics", "CacheStatistics")) {
            $sub = $stats.$section
            if ($null -eq $sub) { continue }
            $props = if ($null -ne $sub.CimInstanceProperties) { $sub.CimInstanceProperties } else { $sub.PSObject.Properties }
            foreach ($p in $props) {
                if ($p.Name -eq "PSComputerName" -or $null -ne $p.Value.CimInstanceProperties) { continue }
                $data.Add([PSCustomObject]@{"Bereich" = $section; "Statistik" = $p.Name; "Wert" = [string]$p.Value})
            }
        }
        if ($data.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine DNS-Statistiken verfügbar"})
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DNSServerScavengingSettings {
    try {
        $scavenging = Get-DnsServerScavenging -ErrorAction Stop
        if ($null -eq $scavenging) {
            return @([PSCustomObject]@{"Information" = "Keine Scavenging-Einstellungen gefunden"})
        }
        return @(
            [PSCustomObject]@{"Setting" = "ScavengingState"; "Wert" = if ($scavenging.ScavengingState) {"Aktiviert"} else {"Deaktiviert"}},
            [PSCustomObject]@{"Setting" = "ScavengingInterval"; "Wert" = [string]$scavenging.ScavengingInterval},
            [PSCustomObject]@{"Setting" = "RefreshInterval"; "Wert" = [string]$scavenging.RefreshInterval},
            [PSCustomObject]@{"Setting" = "NoRefreshInterval"; "Wert" = [string]$scavenging.NoRefreshInterval},
            [PSCustomObject]@{"Setting" = "LastScavengeTime"; "Wert" = [string]$scavenging.LastScavengeTime}
        )
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DNSSecSettings {
    try {
        # Es gibt kein Get-DnsServerDnsSec – DNSSEC-Status je Zone über IsSigned, Details über Get-DnsServerDnsSecZoneSetting
        $zones = @(Get-DnsServerZone -ErrorAction Stop | Where-Object { -not $_.IsAutoCreated -and $_.ZoneType -eq "Primary" -and $_.ZoneName -ne "TrustAnchors" })
        if ($zones.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine primären Zonen gefunden"})
        }
        return $zones | ForEach-Object {
            $zone = $_
            $row = [ordered]@{"Zone" = $zone.ZoneName; "Signiert" = if ($zone.IsSigned) {"Ja"} else {"Nein"}; "DenialOfExistence" = $null; "KeyMaster" = $null; "KSK" = $null; "ZSK" = $null; "RFC5011-Rollover" = $null}
            if ($zone.IsSigned) {
                $sec = Get-DnsServerDnsSecZoneSetting -ZoneName $zone.ZoneName -ErrorAction SilentlyContinue
                $keys = @(Get-DnsServerSigningKey -ZoneName $zone.ZoneName -ErrorAction SilentlyContinue)
                $row["DenialOfExistence"] = [string]$sec.DenialOfExistence
                $row["KeyMaster"] = $sec.KeyMasterServer
                $row["KSK"] = @($keys | Where-Object { [string]$_.KeyType -eq "KeySigningKey" }).Count
                $row["ZSK"] = @($keys | Where-Object { [string]$_.KeyType -eq "ZoneSigningKey" }).Count
                $row["RFC5011-Rollover"] = $sec.EnableRfc5011KeyRollover
            }
            [PSCustomObject]$row
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# EXTENDED DHCP FUNCTIONS (ADDITIONAL)
# ============================================================================

function Get-DHCPServerLeases {
    param([int]$MaxPerScope = 5000, [int]$MaxTotal = 20000)
    try {
        $scopes = @(Get-DhcpServerv4Scope -ErrorAction Stop)
        $leases = [System.Collections.Generic.List[object]]::new()
        foreach ($scope in $scopes) {
            if ($leases.Count -ge $MaxTotal) { break }
            $leases.AddRange(@(Get-DhcpServerv4Lease -ScopeId $scope.ScopeId -ErrorAction SilentlyContinue | Select-Object -First $MaxPerScope))
        }
        if ($leases.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine aktiven DHCP-Leases gefunden"})
        }
        return $leases | Select-Object -First $MaxTotal | ForEach-Object { [PSCustomObject]@{"IP" = [string]$_.IPAddress; "Scope" = [string]$_.ScopeId; "Client" = $_.HostName; "ClientId" = $_.ClientId; "State" = $_.AddressState; "LeaseExpires" = $_.LeaseExpiryTime} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPServerOptions {
    try {
        $options = Get-DhcpServerv4OptionValue -ErrorAction Stop | Sort-Object OptionId
        if ($null -eq $options) {
            return @([PSCustomObject]@{"Information" = "Keine DHCP-Server-Optionen gefunden"})
        }
        return $options | ForEach-Object { [PSCustomObject]@{"OptionID" = $_.OptionId; "Name" = $_.Name; "Value" = (@($_.Value) -join ", ")} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPv4ScopeStatistics {
    try {
        $scopes = @(Get-DhcpServerv4Scope -ErrorAction Stop)
        if ($scopes.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine DHCP-Scopes gefunden"})
        }
        # DhcpServerv4ScopeStatistics: InUse/Free/Reserved/PercentageInUse (AddressesInUse gibt es nur in der Server-Statistik)
        $stats = @(Get-DhcpServerv4ScopeStatistics -ErrorAction SilentlyContinue)
        return $scopes | ForEach-Object {
            $scope = $_
            $s = $stats | Where-Object { [string]$_.ScopeId -eq [string]$scope.ScopeId } | Select-Object -First 1
            [PSCustomObject]@{
                "Scope" = [string]$scope.ScopeId
                "Name" = $scope.Name
                "InUse" = $s.InUse
                "Free" = $s.Free
                "Reserved" = $s.Reserved
                "PercentageInUse" = if ($null -ne $s) { [Math]::Round($s.PercentageInUse, 1) } else { $null }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPServerAuthorization {
    try {
        # In Active Directory autorisierte DHCP-Server
        $servers = @(Get-DhcpServerInDC -ErrorAction Stop | Sort-Object DnsName)
        if ($servers.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine autorisierten DHCP-Server in AD gefunden"})
        }
        $localNames = [System.Collections.Generic.List[object]]::new()
        $localNames.Add($env:COMPUTERNAME)
        try { $localNames.Add([System.Net.Dns]::GetHostEntry([string]::Empty).HostName) } catch { Write-Verbose "FQDN nicht ermittelbar: $($_.Exception.Message)" }
        return $servers | ForEach-Object {
            $name = [string]$_.DnsName
            [PSCustomObject]@{
                "Server" = $name
                "IP" = [string]$_.IPAddress
                "DieserServer" = if (@($localNames | Where-Object { $_ -and ($name -eq $_ -or $name -like "$_.*") }).Count -gt 0) {"Ja"} else {"Nein"}
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DHCPFailover {
    try {
        $failover = @(Get-DhcpServerv4Failover -ErrorAction Stop)
        if ($failover.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine DHCP-Failover-Konfiguration gefunden"})
        }
        return $failover | ForEach-Object { [PSCustomObject]@{"Name" = $_.Name; "Partner" = $_.PartnerServer; "State" = $_.State; "Mode" = $_.Mode; "Role" = $_.ServerRole; "Scopes" = (@($_.ScopeId) | ForEach-Object { [string]$_ }) -join ", "} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# HTML EXPORT FUNCTIONS
# ============================================================================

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

# Tabelle für den HTML-Bericht: feste Spaltenköpfe, Bewertungen farbig. ConvertTo-Html kodiert die Zellwerte selbst
function ConvertTo-ReportTable {
    param([object[]]$Data)
    $html = ($Data | ConvertTo-Html -Fragment -As Table) -join "`r`n"
    $html = $html -replace '(<tr><th>.*?</th></tr>)', '<thead>$1</thead>'
    $tags = [ordered]@{
        critical = 'Critical|Kritisch|Fehler|Error|Failed'
        high     = 'High|Hoch|Risiko(?:: [^<]*)?'
        medium   = 'Medium|Mittel|Warning|Warnung|Prüfen(?:: [^<]*)?|Zeitüberschreitung'
        low      = 'Low|Niedrig|Gering'
        ok       = 'OK(?: \([^<]*\))?|Healthy|Good|Passed|Success'
        neutral  = 'Info|Keine Daten|Abgebrochen|Unbekannt|Unknown'
    }
    foreach ($tag in $tags.Keys) {
        # Umlaute stehen in der Ausgabe kodiert (&#252;)
        $pattern = $tags[$tag] -replace 'ü', '&#252;'
        $html = $html -replace "<td>($pattern)</td>", "<td><span class=`"tag $tag`">`$1</span></td>"
    }
    return $html
}

# Erstellt den HTML-Report als Text. -LinkFiles gibt Dateinamen als Link aus (Übersicht des Gesamtberichts)
function ConvertTo-AuditHtml {
    param(
        [string]$Title,
        [PSObject[]]$Data,
        [string]$Category,
        [switch]$LinkFiles
    )
    # HTML-Encoding aller dynamischen Werte im Berichtskopf (Schutz vor HTML-Injection/XSS)
    $encTitle = [System.Net.WebUtility]::HtmlEncode($Title)
    $encCategory = [System.Net.WebUtility]::HtmlEncode($Category)
    $encServer = [System.Net.WebUtility]::HtmlEncode($env:COMPUTERNAME)
    $encDomain = [System.Net.WebUtility]::HtmlEncode([System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().DomainName)
    
    $htmlHeader = @"
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>WindowsServer_Audit - $encTitle</title>
<style>
$($script:ReportCss)
</style>
</head>
<body>
<header><div>
    <div class="product">WindowsServer_Audit | $encCategory</div>
    <h1>$encTitle</h1>
    <dl class="facts">
        <div><dt>Server</dt><dd>$encServer</dd></div>
        <div><dt>Domäne</dt><dd>$encDomain</dd></div>
        <div><dt>Einträge</dt><dd>$($Data.Count)</dd></div>
        <div><dt>Erstellt am</dt><dd>$(Get-Date -Format 'dd.MM.yyyy HH:mm:ss')</dd></div>
        <div><dt>Erstellt mit</dt><dd>$($script:AppName) $($script:AppVersion)</dd></div>
    </dl>
</div></header>
<main>
"@

    $htmlTable = ConvertTo-ReportTable -Data $Data
    
    # HTML Footer
    $htmlFooter = @"
</main>
<footer><div>$($script:AppName) v$($script:AppVersion) © PhinIT | <a href="https://www.phinit.de">www.phinit.de</a></div></footer>
</body>
</html>
"@
    if ($LinkFiles) { $htmlTable = $htmlTable -replace '<td>((?:[\p{L}\p{Nd}_-]|&#\d+;)+\.(?:csv|html))</td>', '<td><a href="$1">$1</a></td>' }
    return ($htmlHeader + "`r`n" + $htmlTable + "`r`n" + $htmlFooter)
}

function Export-AuditResultsToHtml {
    param(
        [string]$Title,
        [PSObject[]]$Data,
        [string]$Category
    )
    
    try {
        if ($null -eq $Data -or $Data.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Keine Daten zum Exportieren vorhanden!", "Warnung", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning)
            return $false
        }
        
        # Dateiname entspricht dem Bereich
        $fileName = Get-ExportFileName -Area $Title -Extension 'html'
        
        # SaveFileDialog anzeigen
        $dialog = New-Object System.Windows.Forms.SaveFileDialog
        $dialog.Filter = "HTML Files (*.html)|*.html|All Files (*.*)|*.*"
        $dialog.FileName = $fileName
        $dialog.DefaultExt = "html"
        $dialog.InitialDirectory = [Environment]::GetFolderPath("Desktop")
        
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            ConvertTo-AuditHtml -Title $Title -Data $Data -Category $Category | Out-File -FilePath $dialog.FileName -Encoding UTF8 -Force
            
            [System.Windows.MessageBox]::Show("HTML-Export erfolgreich!`n`nDatei: $($dialog.FileName)", "Erfolg", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information)
            
            # Optional: HTML-Datei im Standard-Browser öffnen
            try {
                Start-Process $dialog.FileName
            } catch {
                Write-Verbose $_.Exception.Message
            }
            
            return $true
        }
        
        return $false
    } catch {
        [System.Windows.MessageBox]::Show("HTML-Export Fehler: $_", "Fehler", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error)
        return $false
    }
}

# ============================================================================
# GESAMTBERICHT – alle Audits nacheinander ausführen und speichern
# ============================================================================

# Fragt das Format des Gesamtberichts ab; leere Rückgabe = abgebrochen
function Show-FullReportFormatDialog {
    param(
        [int]$ReportCount,
        [string]$Folder
    )
    [xml]$dialogXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Gesamtbericht" Width="460" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False" FontFamily="Segoe UI" Background="White">
    <StackPanel Margin="20">
        <TextBlock x:Name="TextInfo" TextWrapping="Wrap" Margin="0,0,0,14" />
        <TextBlock Text="In welchem Format sollen die Berichte gespeichert werden?" FontWeight="SemiBold" Margin="0,0,0,8" />
        <RadioButton x:Name="RadioCsv" Content="CSV" Margin="0,0,0,6" />
        <RadioButton x:Name="RadioHtml" Content="HTML" Margin="0,0,0,6" />
        <RadioButton x:Name="RadioBoth" Content="CSV und HTML" IsChecked="True" Margin="0,0,0,18" />
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
            <Button x:Name="ButtonStart" Content="Starten" Width="100" Height="30" Margin="0,0,8,0" IsDefault="True" />
            <Button Content="Abbrechen" Width="100" Height="30" IsCancel="True" />
        </StackPanel>
    </StackPanel>
</Window>
'@
    $dialog = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $dialogXaml))
    $dialog.Owner = $window
    $dialog.FindName('TextInfo').Text = "$ReportCount Bereiche werden nacheinander ausgewertet und einzeln gespeichert unter:`n$Folder`n`nReports nicht installierter Rollen und Anwendungen werden ausgelassen. In großen Umgebungen kann das länger dauern. Der Lauf lässt sich zwischen zwei Bereichen abbrechen."
    $dialog.FindName('ButtonStart').Tag = $dialog
    $dialog.FindName('ButtonStart').Add_Click({ param($s, $e) $s.Tag.DialogResult = $true })
    if ($dialog.ShowDialog() -ne $true) { return @() }
    if ($dialog.FindName('RadioCsv').IsChecked) { return @('CSV') }
    if ($dialog.FindName('RadioHtml').IsChecked) { return @('HTML') }
    return @('CSV', 'HTML')
}

# Alle eingeblendeten Audits der Seitenleiste in Anzeigereihenfolge; Reports nicht installierter Rollen sind ausgeblendet und entfallen.
# Neue Buttons sind dadurch automatisch Teil des Gesamtberichts.
function Get-FullReportItem {
    foreach ($node in $Global:XAML.SelectNodes("//*[local-name()='Expander']//*[local-name()='Button']")) {
        $button = $window.FindName($node.GetAttribute("Name", "http://schemas.microsoft.com/winfx/2006/xaml"))
        if ($script:AuditButtons -notcontains $button -or $button.Visibility -ne [System.Windows.Visibility]::Visible) { continue }
        [PSCustomObject]@{
            Category = ($node.SelectSingleNode("ancestor::*[local-name()='Expander'][1]").GetAttribute('Header') -replace '^[^\p{L}]+', '')
            Area     = [string]$button.Content
            Button   = $button
        }
    }
}

# Speichert das Ergebnis des aktuellen Bereichs. Reine Hinweis- oder Fehlerzeilen landen nur in der Übersicht.
function Save-FullReportItem {
    param([AllowNull()]$Rows, [string[]]$Errors, [double]$Seconds)
    $report = $script:FullReport
    $item = $report.Items[$report.Index]
    $entry = [PSCustomObject][ordered]@{
        Nr = $report.Index + 1; Kategorie = $item.Category; Bereich = $item.Area; Status = 'OK'
        Anzahl = 0; CSV = '-'; HTML = '-'; DauerSekunden = [math]::Round($Seconds, 1); Hinweis = ''
    }
    $report.Overview.Add($entry)
    if ($report.Cancel) { $entry.Status = 'Abgebrochen'; return }

    $notes = [System.Collections.Generic.List[string]]::new()
    $data = @(foreach ($row in $Rows) {
        $columns = @($row.PSObject.Properties.Name)
        if ($columns.Count -eq 1 -and $columns[0] -in @('Fehler', 'Information')) {
            $notes.Add([string]$row.($columns[0]))
            if ($columns[0] -eq 'Fehler') { $entry.Status = 'Fehler' }
        } else { $row }
    })
    foreach ($message in $Errors) { $notes.Add($message); $entry.Status = 'Fehler' }
    $entry.Anzahl = $data.Count
    if ($data.Count -eq 0 -and $entry.Status -eq 'OK') { $entry.Status = 'Keine Daten' }

    if ($data.Count -gt 0) {
        try {
            if ($report.Formats -contains 'CSV') {
                $name = Get-ExportFileName -Area $item.Area -Extension 'csv'
                $data | ConvertTo-CsvSafeObject | Export-Csv -LiteralPath (Join-Path $report.Folder $name) -Encoding UTF8 -NoTypeInformation -ErrorAction Stop
                $entry.CSV = $name
            }
            if ($report.Formats -contains 'HTML') {
                $name = Get-ExportFileName -Area $item.Area -Extension 'html'
                ConvertTo-AuditHtml -Title $item.Area -Data $data -Category $item.Category | Out-File -LiteralPath (Join-Path $report.Folder $name) -Encoding UTF8 -ErrorAction Stop
                $entry.HTML = $name
            }
        } catch {
            $entry.Status = 'Fehler'
            $notes.Add("Speichern fehlgeschlagen: $($_.Exception.Message)")
        }
    }
    $entry.Hinweis = @($notes | Select-Object -Unique) -join ' | '
}

# Startet den nächsten Bereich; nach dem letzten (oder nach Abbruch) wird die Übersicht geschrieben
function Step-FullReport {
    $report = $script:FullReport
    while (-not $report.Cancel -and $report.Index + 1 -lt $report.Items.Count) {
        $report.Index++
        $item = $report.Items[$report.Index]
        $window.FindName("ButtonFullReport").Content = "Abbrechen ($($report.Index + 1)/$($report.Items.Count))"
        $item.Button.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
        if ($null -ne $script:AuditJob) { return }
        # Start fehlgeschlagen: Die Tabelle enthält die Fehlermeldung
        Save-FullReportItem -Rows $DataGridResults.ItemsSource -Errors @() -Seconds 0
    }
    Complete-FullReport
}

function Complete-FullReport {
    $report = $script:FullReport
    # Nicht mehr ausgeführte Bereiche in der Übersicht aufführen
    for ($i = $report.Index + 1; $i -lt $report.Items.Count; $i++) {
        $report.Index = $i
        Save-FullReportItem -Rows $null -Errors @() -Seconds 0
    }
    $script:FullReport = $null
    Set-AuditUiBusy $false
    $window.FindName("ButtonFullReport").Content = 'Gesamtbericht'

    $overview = $report.Overview.ToArray()
    $summary = "Gesamtbericht $(if ($report.Cancel) { 'abgebrochen' } else { 'abgeschlossen' }): " +
        ((@($overview | Group-Object Status | ForEach-Object { "$($_.Count) $($_.Name)" })) -join ', ')
    try {
        if ($report.Formats -contains 'CSV') {
            $overview | ConvertTo-CsvSafeObject | Export-Csv -LiteralPath (Join-Path $report.Folder (Get-ExportFileName -Area '00_Uebersicht' -Extension 'csv')) -Encoding UTF8 -NoTypeInformation -ErrorAction Stop
        }
        if ($report.Formats -contains 'HTML') {
            ConvertTo-AuditHtml -Title 'Gesamtbericht (Übersicht)' -Data $overview -Category 'Alle Bereiche' -LinkFiles |
                Out-File -LiteralPath (Join-Path $report.Folder (Get-ExportFileName -Area '00_Uebersicht' -Extension 'html')) -Encoding UTF8 -ErrorAction Stop
        }
    } catch {
        $summary += ". Übersicht konnte nicht gespeichert werden: $($_.Exception.Message)"
        Set-StatusIndicator -State Error
    }
    Update-Output $overview
    $script:LastAuditTitle = 'Gesamtbericht'
    Update-Status "$summary. Ordner: $($report.Folder)"
    [System.Windows.MessageBox]::Show("$summary.`n`nOrdner:`n$($report.Folder)", "Gesamtbericht", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
}

# Button "Gesamtbericht": Ordner und Format abfragen, dann starten. Während des Laufs bricht der Button ab.
function Start-FullReport {
    if ($null -ne $script:FullReport) {
        $script:FullReport.Cancel = $true
        $window.FindName("ButtonFullReport").Content = 'Wird abgebrochen...'
        if ($null -ne $script:AuditJob) { try { [void]$script:AuditJob.PowerShell.BeginStop($null, $null) } catch { Write-Verbose $_.Exception.Message } }
        return
    }
    if ($null -ne $script:AuditJob) {
        $StatusBarText.Text = "Bitte warten – es läuft bereits ein Audit ($($script:AuditJob.Status))"
        return
    }

    $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderDialog.Description = "Ordner für den Gesamtbericht auswählen. Darin wird ein Unterordner mit Zeitstempel angelegt."
    $folderDialog.ShowNewFolderButton = $true
    if ($folderDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

    $items = @(Get-FullReportItem)
    $target = Join-Path $folderDialog.SelectedPath (Get-ExportFileName -Area "Gesamtbericht_$env:COMPUTERNAME")
    $formats = @(Show-FullReportFormatDialog -ReportCount $items.Count -Folder $target)
    if ($formats.Count -eq 0) { return }
    try {
        New-Item -Path $target -ItemType Directory -ErrorAction Stop | Out-Null
    } catch {
        [System.Windows.MessageBox]::Show("Der Ordner konnte nicht angelegt werden: $($_.Exception.Message)", "Gesamtbericht", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error) | Out-Null
        return
    }
    $script:FullReport = @{ Items = $items; Index = -1; Folder = $target; Formats = $formats; Cancel = $false; Overview = [System.Collections.Generic.List[object]]::new() }
    Set-AuditUiBusy $true
    Step-FullReport
}

# ============================================================================
# EVENT HANDLERS
# ============================================================================

# System Information Buttons
$window.FindName("ButtonSystemInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-SystemInformation" -Status "System Information wird geladen..."
})

$window.FindName("ButtonOSInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-OSDetails" -Status "OS Details werden geladen..."
})

$window.FindName("ButtonHardwareInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-HardwareSummary" -Status "Hardware Info wird geladen..."
})

$window.FindName("ButtonCPUInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-CPUDetails" -Status "CPU Details werden geladen..."
})

$window.FindName("ButtonMemoryInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-MemoryDetails" -Status "Memory Details werden geladen..."
})

$window.FindName("ButtonStorageInfo").Add_Click({
    Start-AuditJob -FunctionName "Get-StorageSummary" -Status "Storage Info wird geladen..."
})

# Network Buttons
$window.FindName("ButtonNetConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-NetworkConfiguration" -Status "Netzwerk IP Konfiguration wird geladen..."
})

$window.FindName("ButtonNetAdapters").Add_Click({
    Start-AuditJob -FunctionName "Get-NetworkAdapters" -Status "Netzwerk Adapter werden geladen..."
})

$window.FindName("ButtonTCPConnections").Add_Click({
    Start-AuditJob -FunctionName "Get-ActiveConnections" -Status "Aktive Verbindungen werden geladen..."
})

$window.FindName("ButtonFirewallRules").Add_Click({
    Start-AuditJob -FunctionName "Get-FirewallRules" -Status "Firewall Regeln werden geladen..."
})

# Services Buttons
$window.FindName("ButtonAutomaticServices").Add_Click({
    Start-AuditJob -FunctionName "Get-AutomaticServices" -Status "Automatische Services werden geladen..."
})

$window.FindName("ButtonRunningServices").Add_Click({
    Start-AuditJob -FunctionName "Get-RunningServices" -Status "Laufende Services werden geladen..."
})

$window.FindName("ButtonScheduledTasks").Add_Click({
    Start-AuditJob -FunctionName "Get-ScheduledTasks" -Status "Geplante Tasks werden geladen..."
})

# Roles & Features Buttons
$window.FindName("ButtonInstalledFeatures").Add_Click({
    Start-AuditJob -FunctionName "Get-InstalledFeatures" -Status "Installierte Features werden geladen..."
})

$window.FindName("ButtonInstalledPrograms").Add_Click({
    Start-AuditJob -FunctionName "Get-InstalledPrograms" -Status "Installierte Programme werden geladen..."
})

$window.FindName("ButtonWindowsUpdates").Add_Click({
    Start-AuditJob -FunctionName "Get-WindowsUpdates" -Status "Windows Updates werden geladen..."
})

# Event Logs Buttons
$window.FindName("ButtonSystemEvents").Add_Click({
    Start-AuditJob -FunctionName "Get-SystemEvents" -Status "System Events werden geladen..."
})

$window.FindName("ButtonAppEvents").Add_Click({
    Start-AuditJob -FunctionName "Get-ApplicationEvents" -Status "Application Events werden geladen..."
})

$window.FindName("ButtonSecurityEvents").Add_Click({
    Start-AuditJob -FunctionName "Get-SecurityEvents" -Status "Security Events werden geladen..."
})

$window.FindName("ButtonFailedLogons").Add_Click({
    Start-AuditJob -FunctionName "Get-FailedLogons" -Status "Failed Logons werden geladen..."
})

$window.FindName("ButtonAccountLockouts").Add_Click({
    Start-AuditJob -FunctionName "Get-AccountLockouts" -Status "Account Lockouts werden geladen..."
})

# Security & Users Buttons
$window.FindName("ButtonLocalUsers").Add_Click({
    Start-AuditJob -FunctionName "Get-LocalUsers" -Status "Lokale Benutzer werden geladen..."
})

$window.FindName("ButtonLocalGroups").Add_Click({
    Start-AuditJob -FunctionName "Get-LocalGroups" -Status "Lokale Gruppen werden geladen..."
})

$window.FindName("ButtonPrivilegeAudit").Add_Click({
    Start-AuditJob -FunctionName "Get-PrivilegeAudit" -Status "Privilege Audit wird geladen..."
})

# Active Directory Buttons
$window.FindName("ButtonADDC").Add_Click({
    Start-AuditJob -FunctionName "Get-ADDomainControllerExtended" -Status "AD Domain Controller werden geladen..."
})

$window.FindName("ButtonADDomain").Add_Click({
    Start-AuditJob -FunctionName "Get-ADDomainInfo" -Status "AD Domain Info wird geladen..."
})

$window.FindName("ButtonADForest").Add_Click({
    Start-AuditJob -FunctionName "Get-ADForestInfo" -Status "AD Forest Info wird geladen..."
})

$window.FindName("ButtonADOUs").Add_Click({
    Start-AuditJob -FunctionName "Get-ADOUs" -Status "AD OUs werden geladen..."
})

$window.FindName("ButtonADAdmins").Add_Click({
    Start-AuditJob -FunctionName "Get-ADDomainAdmins" -Status "AD Admins werden geladen..."
})

$window.FindName("ButtonADComputers").Add_Click({
    Start-AuditJob -FunctionName "Get-ADComputers" -Status "AD Computer werden geladen..."
})

$window.FindName("ButtonADReplStatus").Add_Click({
    Start-AuditJob -FunctionName "Get-ADReplicationStatus" -Status "AD Replication Status wird geladen..."
})

$window.FindName("ButtonADTrusts").Add_Click({
    Start-AuditJob -FunctionName "Get-ADTrusts" -Status "AD Trusts werden geladen..."
})

$window.FindName("ButtonADGPO").Add_Click({
    Start-AuditJob -FunctionName "Get-ADGroupPolicySummary" -Status "AD GPOs werden geladen..."
})

$window.FindName("ButtonADClustering").Add_Click({
    Start-AuditJob -FunctionName "Get-ADClusterInformation" -Status "AD Clustering wird geladen..."
})

# DNS Buttons
$window.FindName("ButtonDNSConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSConfiguration" -Status "DNS Konfiguration wird geladen..."
})

$window.FindName("ButtonDNSZones").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSZones" -Status "DNS Zones werden geladen..."
})

$window.FindName("ButtonDNSForwarders").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSForwarders" -Status "DNS Forwarders werden geladen..."
})

$window.FindName("ButtonDNSCache").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSCache" -Status "DNS Cache wird geladen..."
})

# DHCP Buttons
$window.FindName("ButtonDHCPConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPConfiguration" -Status "DHCP Konfiguration wird geladen..."
})

$window.FindName("ButtonDHCPv4Scopes").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPv4Scopes" -Status "DHCP IPv4 Scopes werden geladen..."
})

$window.FindName("ButtonDHCPv6Scopes").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPv6Scopes" -Status "DHCP IPv6 Scopes werden geladen..."
})

$window.FindName("ButtonDHCPReservations").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPReservations" -Status "DHCP Reservations werden geladen..."
})

# IIS Buttons
$window.FindName("ButtonIISWebsites").Add_Click({
    Start-AuditJob -FunctionName "Get-IISWebsites" -Status "IIS Websites werden geladen..."
})

$window.FindName("ButtonIISAppPools").Add_Click({
    Start-AuditJob -FunctionName "Get-IISAppPools" -Status "IIS App Pools werden geladen..."
})

$window.FindName("ButtonIISBindings").Add_Click({
    Start-AuditJob -FunctionName "Get-IISBindings" -Status "IIS Bindings werden geladen..."
})

# RDS Buttons
$window.FindName("ButtonRDSCollections").Add_Click({
    Start-AuditJob -FunctionName "Get-RDSCollections" -Status "RDS Collections werden geladen..."
})

$window.FindName("ButtonRDSSessionHosts").Add_Click({
    Start-AuditJob -FunctionName "Get-RDSSessionHosts" -Status "RDS Session Hosts werden geladen..."
})

$window.FindName("ButtonRDSLicensing").Add_Click({
    Start-AuditJob -FunctionName "Get-RDSActiveLicensing" -Status "RDS Licensing wird geladen..."
})

# DFS Buttons
$window.FindName("ButtonDFSNamespaces").Add_Click({
    Start-AuditJob -FunctionName "Get-DFSNamespaces" -Status "DFS Namespaces werden geladen..."
})

$window.FindName("ButtonDFSReplication").Add_Click({
    Start-AuditJob -FunctionName "Get-DFSReplicationGroups" -Status "DFS Replication Groups werden geladen..."
})

# Print Server Buttons
$window.FindName("ButtonPrinters").Add_Click({
    Start-AuditJob -FunctionName "Get-PrintServers" -Status "Printers werden geladen..."
})

$window.FindName("ButtonPrinterDrivers").Add_Click({
    Start-AuditJob -FunctionName "Get-PrinterDrivers" -Status "Printer Drivers werden geladen..."
})

# WSUS Buttons
$window.FindName("ButtonWSUSConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-WSUSConfiguration" -Status "WSUS Konfiguration wird geladen..."
})

$window.FindName("ButtonWSUSGroups").Add_Click({
    Start-AuditJob -FunctionName "Get-WSUSComputerTargetGroups" -Status "WSUS Computer Target Groups werden geladen..."
})

$window.FindName("ButtonWSUSUpdates").Add_Click({
    Start-AuditJob -FunctionName "Get-WSUSUpdates" -Status "WSUS Updates werden geladen..."
})

# Hyper-V Buttons
$window.FindName("ButtonHyperVVMs").Add_Click({
    Start-AuditJob -FunctionName "Get-HyperVVirtualMachines" -Status "Hyper-V VMs werden geladen..."
})

$window.FindName("ButtonHyperVSwitches").Add_Click({
    Start-AuditJob -FunctionName "Get-HyperVSwitches" -Status "Hyper-V Switches werden geladen..."
})

$window.FindName("ButtonHyperVSnapshots").Add_Click({
    Start-AuditJob -FunctionName "Get-HyperVSnapshots" -Status "Hyper-V Snapshots werden geladen..."
})

# NRAS/NPS Buttons
$window.FindName("ButtonNPASConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-NPASConfiguration" -Status "NRAS/NPS Konfiguration wird geladen..."
})

$window.FindName("ButtonNASClients").Add_Click({
    Start-AuditJob -FunctionName "Get-NASClients" -Status "NAS Clients werden geladen..."
})

# KMS Buttons
$window.FindName("ButtonKMSConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-KMSConfiguration" -Status "KMS Konfiguration wird geladen..."
})

# WDS Buttons
$window.FindName("ButtonWDSConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-WDSConfiguration" -Status "WDS Konfiguration wird geladen..."
})

$window.FindName("ButtonWDSBootImages").Add_Click({
    Start-AuditJob -FunctionName "Get-WDSBootImages" -Status "WDS Boot Images werden geladen..."
})

$window.FindName("ButtonWDSInstallImages").Add_Click({
    Start-AuditJob -FunctionName "Get-WDSInstallImages" -Status "WDS Install Images werden geladen..."
})

# File Services Buttons
$window.FindName("ButtonFileShares").Add_Click({
    Start-AuditJob -FunctionName "Get-FileShares" -Status "File Shares werden geladen..."
})

$window.FindName("ButtonSharePermissions").Add_Click({
    Start-AuditJob -FunctionName "Get-FileSharePermissions" -Status "Share Permissions werden geladen..."
})

$window.FindName("ButtonFileQuotas").Add_Click({
    Start-AuditJob -FunctionName "Get-FileServerQuotas" -Status "File Quotas werden geladen..."
})

$window.FindName("ButtonShadowCopies").Add_Click({
    Start-AuditJob -FunctionName "Get-ShadowCopies" -Status "Shadow Copies werden geladen..."
})

# Export & Clear Buttons
# CSV-Button exportiert direkt als CSV (bisher Ja/Nein-Abfrage CSV/HTML – Schließen des Dialogs löste den HTML-Export aus)
$window.FindName("ButtonExportCSV").Add_Click({
    try {
        if ($null -eq $DataGridResults.ItemsSource -or $DataGridResults.ItemsSource.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Keine Daten zum Exportieren vorhanden!", "Fehler", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning)
            return
        }

        $dialog = New-Object System.Windows.Forms.SaveFileDialog
        $dialog.Filter = "CSV Files (*.csv)|*.csv|Text Files (*.txt)|*.txt|All Files (*.*)|*.*"
        $dialog.DefaultExt = "csv"
        $dialog.FileName = Get-ExportFileName -Area $script:LastAuditTitle -Extension 'csv'
        $dialog.InitialDirectory = [Environment]::GetFolderPath("Desktop")

        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $exportPath = $dialog.FileName

            # Daten zu CSV exportieren (mit Schutz vor CSV-/Formel-Injection)
            $DataGridResults.ItemsSource | ConvertTo-CsvSafeObject | Export-Csv -Path $exportPath -Encoding UTF8 -NoTypeInformation -Force

            Update-Status "CSV-Export erfolgreich: $exportPath"
            [System.Windows.MessageBox]::Show("CSV-Export erfolgreich abgeschlossen!`n`nDatei: $exportPath", "Erfolg", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information)
        }
    } catch {
        Update-Status "Export Fehler: $_"
        Set-StatusIndicator -State Error
        [System.Windows.MessageBox]::Show("Fehler beim Export: $_", "Fehler", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error)
    }
})

$window.FindName("ButtonFullReport").Add_Click({ Start-FullReport })

$window.FindName("ButtonClearOutput").Add_Click({
    Clear-Output
    Update-Status "Output gelöscht"
    Set-StatusIndicator -State Ready
})

# Help / About / Website (Kopf- und Fußzeile wie ActiveDirectory_Audit)
$window.FindName("ButtonHelp").Add_Click({
    [System.Windows.MessageBox]::Show(
        "$($script:AppName) – Kurzanleitung`n`n" +
        "1. Audit-Kategorie in der linken Seitenleiste aufklappen.`n`n" +
        "2. Gewünschte Prüfung anklicken – das Audit läuft im Hintergrund, die Fußzeile zeigt Status und Laufzeit.`n`n" +
        "3. Ergebnisse in der Tabelle sortieren/markieren.`n`n" +
        "4. 'Export CSV' bzw. 'Export HTML' speichert die aktuellen Ergebnisse.`n`n" +
        "5. 'Gesamtbericht' führt alle angezeigten Audits nacheinander aus und speichert je Bereich eine Datei im gewählten Ordner.`n`n" +
        "Beim Start werden die installierten Rollen und Server-Anwendungen erkannt; nur deren Audits erscheinen in der Seitenleiste. " +
        "'Detected Roles & Applications' zeigt das Ergebnis und erkennt nach Änderungen neu.",
        "Help",
        [System.Windows.MessageBoxButton]::OK,
        [System.Windows.MessageBoxImage]::Information
    ) | Out-Null
})

$window.FindName("ButtonAbout").Add_Click({
    [System.Windows.MessageBox]::Show(
        "$($script:AppName) v$($script:AppVersion) ($($script:AppDate))`n`n" +
        "Windows Server Audit Tool`n`n" +
        "• $($script:AuditButtons.Count) Audits, angezeigt je nach installierten Rollen und Anwendungen`n" +
        "• Ausführung im Hintergrund (GUI bleibt bedienbar)`n" +
        "• Export als CSV und HTML, einzeln oder als Gesamtbericht`n`n" +
        "© PhinIT - www.phinit.de",
        "About $($script:AppName)",
        [System.Windows.MessageBoxButton]::OK,
        [System.Windows.MessageBoxImage]::Information
    ) | Out-Null
})

$window.FindName("linkWebsite").Add_MouseLeftButtonUp({
    try { Start-Process -FilePath 'https://www.phinit.de' } catch { Update-Status "Website konnte nicht geöffnet werden: $($_.Exception.Message)" }
})

$window.FindName("ButtonExportHTML").Add_Click({
    try {
        if ($null -eq $DataGridResults.ItemsSource -or $DataGridResults.ItemsSource.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Keine Daten zum Exportieren vorhanden!", "Fehler", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning)
            return
        }
        
        # HTML Export
        $title = $script:LastAuditTitle
        if ([string]::IsNullOrWhiteSpace($title)) { $title = $script:AppName }
        
        Export-AuditResultsToHtml -Title $title -Data $DataGridResults.ItemsSource -Category "Audit"
    } catch {
        Update-Status "Export Fehler: $_"
        [System.Windows.MessageBox]::Show("Fehler beim Export: $_", "Fehler", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error)
    }
})

# ============================================================================
# EXTENDED CERTIFICATE FUNCTIONS
# ============================================================================

function Get-InstalledCertificates {
    try {
        return @(Get-ChildItem -Path Cert:\LocalMachine\My -ErrorAction Stop | Sort-Object NotAfter) | ForEach-Object {
            $keySize = $_.PublicKey.Key.KeySize
            $issues = @()
            if ($_.NotAfter -lt (Get-Date)) { $issues += "Abgelaufen" }
            if ($_.SignatureAlgorithm.FriendlyName -match 'md5|sha1') { $issues += "Schwache Signatur" }
            if ($_.PublicKey.Oid.Value -eq '1.2.840.113549.1.1.1' -and $keySize -and $keySize -lt 2048) { $issues += "RSA < 2048 Bit" }
            [PSCustomObject]@{
                "Subject" = $_.Subject
                "DNS-Namen" = (@($_.DnsNameList) -join ', ')
                "Issuer" = $_.Issuer
                "ValidFrom" = $_.NotBefore
                "ValidTo" = $_.NotAfter
                "DaysLeft" = [Math]::Floor(($_.NotAfter - (Get-Date)).TotalDays)
                "Signatur" = $_.SignatureAlgorithm.FriendlyName
                "PrivateKey" = $_.HasPrivateKey
                "Thumbprint" = $_.Thumbprint
                "Bewertung" = if ($issues.Count -gt 0) { "Risiko: " + ($issues -join '; ') } else { "OK" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-CertificateAuthorities {
    try {
        $stores = [ordered]@{ "Root" = "Stammzertifizierungsstelle"; "CA" = "Zwischenzertifizierungsstelle" }
        return $stores.Keys | ForEach-Object {
            $store = $_
            Get-ChildItem -Path "Cert:\LocalMachine\$store" -ErrorAction Stop | Where-Object { $_ -is [System.Security.Cryptography.X509Certificates.X509Certificate2] } | Sort-Object Subject | ForEach-Object {
                [PSCustomObject]@{
                    "Speicher" = $stores[$store]
                    "CA-Name" = $_.Subject
                    "Issuer" = $_.Issuer
                    "ValidFrom" = $_.NotBefore
                    "ValidTo" = $_.NotAfter
                    "Thumbprint" = $_.Thumbprint
                    # Nicht selbstsignierte Zertifikate im Root-Speicher stören die Zertifikatsanmeldung (Schannel)
                    "Hinweis" = if ($store -eq 'Root' -and $_.Subject -ne $_.Issuer) { "Nicht selbstsigniert – gehört in den Zwischenspeicher" } elseif ($_.NotAfter -lt (Get-Date)) { "Abgelaufen" } else { "" }
                }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ExpiringCertificates {
    try {
        $certs = Get-ChildItem -Path Cert:\LocalMachine\My -ErrorAction Stop
        $expiring = [System.Collections.Generic.List[object]]::new()
        foreach ($cert in $certs) {
            $daysLeft = [int][Math]::Floor(($cert.NotAfter - (Get-Date)).TotalDays)
            if ($daysLeft -le 90) {
                $expiring.Add([ordered]@{
                    "Subject" = $cert.Subject
                    "DaysLeft" = $daysLeft
                    "ExpiresOn" = $cert.NotAfter
                    "Thumbprint" = $cert.Thumbprint
                    "Status" = if ($daysLeft -lt 0) {"ABGELAUFEN"} elseif ($daysLeft -le 30) {"KRITISCH"} else {"WARNUNG"}
                })
            }
        }
        if ($expiring.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine abgelaufenen oder in den nächsten 90 Tagen ablaufenden Zertifikate"})
        }
        return $expiring | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# ============================================================================
# MICROSOFT SERVER ROLES FUNCTIONS
# ============================================================================

# Erkennt Windows-Rollen und Server-Anwendungen. "Kennung" entspricht der Rollenkennung (Tag) der Buttons in der Seitenleiste.
function Get-InstalledServerRole {
    # Service dient als Ersatz, wenn Get-WindowsFeature nicht verfügbar ist (Client-Betriebssystem, fehlende Rechte)
    $roles = @(
        @{ Id = 'ADDS'; Name = 'Active Directory Domain Services'; Feature = 'AD-Domain-Services' }
        @{ Id = 'DNS'; Name = 'DNS Server'; Feature = 'DNS'; Service = 'DNS' }
        @{ Id = 'DHCP'; Name = 'DHCP Server'; Feature = 'DHCP'; Service = 'DHCPServer' }
        @{ Id = 'IIS'; Name = 'IIS Web Server'; Feature = 'Web-WebServer'; Service = 'W3SVC' }
        @{ Id = 'RDSBroker'; Name = 'Remote Desktop Connection Broker'; Feature = 'RDS-Connection-Broker'; Service = 'Tssdis' }
        @{ Id = 'RDSLicensing'; Name = 'Remote Desktop Licensing'; Feature = 'RDS-Licensing'; Service = 'TermServLicensing' }
        @{ Id = 'DFSN'; Name = 'DFS Namespaces'; Feature = 'FS-DFS-Namespace'; Service = 'Dfs' }
        @{ Id = 'DFSR'; Name = 'DFS Replication'; Feature = 'FS-DFS-Replication'; Service = 'DFSR' }
        @{ Id = 'FSRM'; Name = 'File Server Resource Manager'; Feature = 'FS-Resource-Manager'; Service = 'SrmSvc' }
        @{ Id = 'Print'; Name = 'Print Server'; Feature = 'Print-Server' }
        @{ Id = 'WSUS'; Name = 'Windows Server Update Services'; Feature = 'UpdateServices'; Service = 'WsusService' }
        @{ Id = 'HyperV'; Name = 'Hyper-V'; Feature = 'Hyper-V'; Service = 'vmms' }
        @{ Id = 'NPS'; Name = 'Network Policy Server'; Feature = 'NPAS'; Service = 'IAS' }
        @{ Id = 'KMS'; Name = 'KMS / Volume Activation'; Feature = 'VolumeActivation' }
        @{ Id = 'WDS'; Name = 'Windows Deployment Services'; Feature = 'WDS'; Service = 'WDSServer' }
        @{ Id = 'Cluster'; Name = 'Failover Clustering'; Feature = 'Failover-Clustering'; Service = 'ClusSvc' }
        @{ Id = 'Backup'; Name = 'Windows Server Backup'; Feature = 'Windows-Server-Backup' }
    )
    try {
        $features = $null
        try {
            $features = @(Get-WindowsFeature -ErrorAction Stop | Where-Object { $_.Installed } | ForEach-Object { $_.Name })
        } catch { Write-Verbose "Get-WindowsFeature nicht verfügbar: $($_.Exception.Message)" }
        # Eine leere Liste ist auf einem Server nicht möglich und zählt deshalb als "nicht verfügbar"
        $useFeatures = $null -ne $features -and $features.Count -gt 0
        $services = @(Get-Service -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })

        $rows = foreach ($role in $roles) {
            $source = ''
            if ($useFeatures) {
                if ($features -contains $role.Feature) { $source = "Feature $($role.Feature)" }
            } elseif ($role.Service -and $services -contains $role.Service) {
                $source = "Dienst $($role.Service)"
            }
            if (-not $source) {
                switch ($role.Id) {
                    'ADDS' {
                        if ((Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\ProductOptions' -Name 'ProductType') -eq 'LanmanNT') { $source = 'Domänencontroller' }
                    }
                    'KMS' {
                        # Ein KMS-Host lässt sich auch ohne die Rolle "Volumenaktivierungsdienste" einrichten
                        $licensing = Get-CimInstance -ClassName SoftwareLicensingService -Property IsKeyManagementServiceMachine -ErrorAction SilentlyContinue
                        if ($licensing.IsKeyManagementServiceMachine -eq 1) { $source = 'KMS-Host aktiv' }
                    }
                    'Backup' {
                        if (-not $useFeatures -and (Get-Command Get-WBBackupSet -ErrorAction SilentlyContinue)) { $source = 'PowerShell-Modul' }
                    }
                }
            }
            [PSCustomObject]@{
                "Typ" = "Windows-Rolle"; "Name" = $role.Name; "Installiert" = if ($source) { "Ja" } else { "Nein" }
                "Erkannt über" = $source; "Kennung" = $role.Id
            }
        }
        $applications = foreach ($group in (Get-ServerApplicationInstance | Group-Object { $_.Application.Id })) {
            [PSCustomObject]@{
                "Typ" = "Server-Anwendung"; "Name" = $group.Group[0].Application.Name; "Installiert" = "Ja"
                "Erkannt über" = (@($group.Group | ForEach-Object { if ($_.Service) { "Dienst $($_.Service)" } else { "Prozess $($_.Executable)" } } | Select-Object -Unique) -join ', ')
                "Kennung" = $group.Name
            }
        }
        return @(@($rows | Sort-Object { $_.Installiert -ne 'Ja' }, Name) + @($applications | Sort-Object Name) | Where-Object { $null -ne $_ })
    } catch {
        return @([PSCustomObject]@{"Fehler" = "Rollenerkennung: " + $_.Exception.Message})
    }
}

# Wert eines Aufrufparameters: "-f Datei", "--config=Datei" oder ohne führendes "-" als Muster (z. B. "*.conf")
function Get-CommandLineArgument {
    param([string]$CommandLine, [string[]]$Names)
    $tokens = @([regex]::Matches($CommandLine, '(?:[^\s"]|"[^"]*")+') | ForEach-Object { $_.Value -replace '"', '' })
    foreach ($name in $Names) {
        for ($i = 1; $i -lt $tokens.Count; $i++) {
            if ($name -notlike '-*') {
                if ($tokens[$i] -like $name -and $tokens[$i] -notlike '-*') { return $tokens[$i] }
            } elseif ($tokens[$i] -ceq $name -and $i + 1 -lt $tokens.Count) {
                return $tokens[$i + 1]
            } elseif ($tokens[$i].StartsWith("$name=", [StringComparison]::Ordinal)) {
                return $tokens[$i].Substring($name.Length + 1)
            }
        }
    }
}

# Findet Server-Anwendungen des Katalogs über Dienste und – z. B. bei XAMPP – über laufende Prozesse ohne eigenen Dienst
function Get-ServerApplicationInstance {
    param([string]$Id)
    $catalog = @(Get-ServerApplicationCatalog | Where-Object { -not $Id -or $_.Id -eq $Id })
    $processes = @(Get-CimInstance -ClassName Win32_Process -Property ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine -ErrorAction SilentlyContinue)
    $processById = @{}
    foreach ($process in $processes) { $processById[[int]$process.ProcessId] = $process }

    $services = @(foreach ($service in @(Get-CimInstance -ClassName Win32_Service -ErrorAction Stop)) {
        $commandLine = [Environment]::ExpandEnvironmentVariables([string]$service.PathName)
        $executable = if ($commandLine -match '^\s*"([^"]+)"') { $Matches[1] } elseif ($commandLine -match '^\s*(.+?\.exe)(\s|$)') { $Matches[1] } else { $commandLine.Trim() }
        $parameters = "HKLM:\SYSTEM\CurrentControlSet\Services\$($service.Name)\Parameters"
        if ($executable -match '(^|[\\/])(nssm|srvany)[^\\/]*\.exe$') {
            # Dienst-Wrapper: Das eigentliche Programm steht in der Registry
            $application = [string](Get-AuditRegistryValue -Path $parameters -Name 'Application')
            if ($application) {
                $executable = [Environment]::ExpandEnvironmentVariables($application) -replace '"', ''
                $commandLine = "`"$executable`" $(Get-AuditRegistryValue -Path $parameters -Name 'AppParameters')"
            }
        } elseif ($executable -match '(^|[\\/])(httpd|apache)\.exe$') {
            # Apache legt die Aufrufparameter des Dienstes in der Registry ab
            $configArgs = @(Get-AuditRegistryValue -Path $parameters -Name 'ConfigArgs' | Where-Object { $_ } | ForEach-Object { if ($_ -match '\s') { "`"$_`"" } else { $_ } })
            $commandLine = "$commandLine $($configArgs -join ' ')"
        }
        [PSCustomObject]@{ Cim = $service; Executable = $executable; CommandLine = $commandLine }
    })
    $serviceByProcess = @{}
    foreach ($service in $services) {
        if ($service.Cim.ProcessId -gt 0 -and $service.Executable -notmatch '(^|[\\/])(svchost|services|lsass)\.exe$') { $serviceByProcess[[int]$service.Cim.ProcessId] = $service }
    }

    foreach ($application in $catalog) {
        $servicePaths = @()
        foreach ($service in $services) {
            $fileName = $service.Executable -replace '^.*[\\/]', ''
            $isMatch = ($application.Exe -and $fileName -match $application.Exe) -or ($application.Service -and $service.Cim.Name -match $application.Service)
            if (-not $isMatch) { continue }
            $servicePaths += $service.Executable
            [PSCustomObject]@{
                Application = $application; Service = $service.Cim.Name; Status = [string]$service.Cim.State; StartMode = [string]$service.Cim.StartMode
                Account = [string]$service.Cim.StartName; Executable = $service.Executable; CommandLine = $service.CommandLine
                ProcessIds = @(if ($service.Cim.ProcessId -gt 0) { [int]$service.Cim.ProcessId })
            }
        }
        if (-not $application.Exe) { continue }

        $running = @($processes | Where-Object { $_.Name -match $application.Exe -and $_.ExecutablePath -and $servicePaths -notcontains $_.ExecutablePath })
        foreach ($group in ($running | Group-Object ExecutablePath)) {
            $first = $group.Group[0]
            # Übergeordneten Dienst suchen (z. B. WinSW); ohne Treffer läuft die Anwendung ohne Dienst
            $owner = $null
            $parentId = [int]$first.ParentProcessId
            for ($level = 0; $level -lt 5 -and $parentId -gt 0 -and $null -eq $owner; $level++) {
                $owner = $serviceByProcess[$parentId]
                $parentId = if ($processById.ContainsKey($parentId)) { [int]$processById[$parentId].ParentProcessId } else { 0 }
            }
            # PostgreSQL & Co.: Der Dienst derselben Anwendung ist bereits erfasst
            if ($null -ne $owner -and $servicePaths -contains $owner.Executable) { continue }
            [PSCustomObject]@{
                Application = $application; Service = if ($owner) { $owner.Cim.Name } else { '' }; Status = 'Running'
                StartMode = if ($owner) { [string]$owner.Cim.StartMode } else { 'Kein Dienst' }; Account = if ($owner) { [string]$owner.Cim.StartName } else { '' }
                Executable = $first.ExecutablePath; CommandLine = [string]$first.CommandLine
                ProcessIds = @($group.Group | ForEach-Object { [int]$_.ProcessId })
            }
        }
    }
}

# Konfigurationsdateien einer Instanz: Pfad aus dem Aufruf, sonst die üblichen Speicherorte
function Get-ServerApplicationConfigFile {
    param([Parameter(Mandatory = $true)]$Instance)
    $application = $Instance.Application
    if (-not $application.Config) { return }
    $directory = $Instance.Executable -replace '[\\/][^\\/]*$', ''
    $tokens = @{
        '{dir}' = $directory
        '{root}' = $directory -replace '[\\/][^\\/]*$', ''
        '{programdata}' = [string]$env:ProgramData
        '{systemprofile}' = "$env:SystemRoot\System32\config\systemprofile"
    }
    $expand = {
        param([string]$Template)
        foreach ($token in $tokens.Keys) { $Template = $Template.Replace($token, $tokens[$token]) }
        $Template
    }
    $homePath = if ($application.HomeArg) { Get-CommandLineArgument -CommandLine $Instance.CommandLine -Names $application.HomeArg }
    if (-not $homePath) { $homePath = & $expand $application.Home }
    $tokens['{home}'] = $homePath -replace '[\\/]+$', ''

    $configured = if ($application.ConfigArg) { Get-CommandLineArgument -CommandLine $Instance.CommandLine -Names $application.ConfigArg }
    if ($configured) {
        if ($configured -notmatch '^([a-zA-Z]:)?[\\/]') { $configured = Join-Path $tokens['{home}'] $configured }
        return [PSCustomObject]@{ Path = $configured; Home = $tokens['{home}']; Exists = Test-Path -LiteralPath $configured -PathType Leaf }
    }
    foreach ($entry in $application.Config) {
        $path = $entry -split '\|' | ForEach-Object { & $expand $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
        if ($path) { [PSCustomObject]@{ Path = $path; Home = $tokens['{home}']; Exists = $true } }
    }
}

# Kennwörter, Schlüssel und Tokens werden nie ausgegeben, nur ihr Vorhandensein
function Protect-ConfigValue {
    param([string]$Name, [AllowEmptyString()][string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return $Value }
    $mask = '*** (gesetzt)'
    $isSecret = $Name -match 'pass|pwd|secret|token$|credential|masterauth|api[-_]?key|access[-_]?key|private[-_]?key$|connection[-_]?string|(^|[/@_.\s-])(hash|salt)$'
    # Einstellungen, die nur so ähnlich heißen (Weiterleitungen, Passivmodus, Kennwortrichtlinien)
    $isHarmless = $Name -match '(proxy|fastcgi|uwsgi|scgi|grpc|memcached)_pass$|^ProxyPass|^PassEnv|passive|compass|validate_password|password_(encryption|lifetime|history|reuse|require)' -or
        $Value -match '^"?(yes|no|on|off|true|false|none|prohibit-password|without-password)"?$'
    if ($isSecret -and -not $isHarmless) { return $mask }
    if ($Value -match '(passw(or)?[dt]|passphrase|pwd|secret|token|api[-_]?key)["'']?\s*[=:\s]\s*\S' -or $Value -match '\b(Basic|Bearer)\s+[\w+/=.~-]{8,}') { return $mask }
    # Zugangsdaten in Adressen und Redis-ACLs (user name on >kennwort #hash)
    $Value = $Value -replace '(://[^/\s:@]*):[^/\s@]+@', '$1:***@'
    if ($Name -eq 'user') { $Value = $Value -replace '(^|\s)[><#!]\S+', '$1***' }
    return $Value
}

# Liest eine Konfigurationsdatei als Zeilen (Abschnitt, Einstellung, Wert); Kommentare entfallen
function ConvertFrom-ServerConfig {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][ValidateSet('apache', 'nginx', 'ini', 'conf', 'yaml', 'xml', 'json')][string]$Format,
        # Apache-Variablen (Define), gelten über alle eingebundenen Dateien
        [hashtable]$Variables = @{}
    )
    if ((Get-Item -LiteralPath $Path -Force -ErrorAction Stop).Length -gt 5MB) { throw "Datei ist größer als 5 MB und wird nicht ausgewertet" }
    $result = [System.Collections.Generic.List[object]]::new()
    $add = {
        param([string]$Section, [string]$Name, [string]$Value)
        # In Baumformaten kann auch der übergeordnete Knoten "password" heißen
        $secretName = if ($Format -in 'xml', 'yaml', 'json') { "$Section/$Name" } else { $Name }
        $result.Add([PSCustomObject]@{ Abschnitt = $Section; Einstellung = $Name; Wert = Protect-ConfigValue -Name $secretName -Value $Value })
    }

    if ($Format -eq 'xml') {
        $xml = New-Object System.Xml.XmlDocument
        $xml.XmlResolver = $null
        $xml.Load((Resolve-Path -LiteralPath $Path).ProviderPath)
        $walk = {
            param($Node, [string]$Section)
            $children = @($Node.ChildNodes | Where-Object { $_.NodeType -eq 'Element' })
            $label = if ($Node.HasAttribute('name')) { $Node.GetAttribute('name') } else { $Node.GetAttribute('Name') }
            $text = if ($children.Count -eq 0) { $Node.InnerText.Trim() } else { '' }
            if ($children.Count -eq 0 -and ($text -or $Node.Attributes.Count -eq 0)) {
                & $add $Section $(if ($label) { $label } else { $Node.LocalName }) $text
                return
            }
            $own = "$Section/$($Node.LocalName)".TrimStart('/')
            if ($label) { $own += "[$label]" }
            elseif ($Node.ParentNode.NodeType -eq 'Element') {
                # Gleichnamige Geschwister (z. B. mehrere Connector) durchnummerieren
                $twins = @($Node.ParentNode.ChildNodes | Where-Object { $_.LocalName -eq $Node.LocalName })
                if ($twins.Count -gt 1) { $own += "[$([array]::IndexOf($twins, $Node) + 1)]" }
            }
            foreach ($attribute in $Node.Attributes) { & $add $own $attribute.Name $attribute.Value }
            foreach ($child in $children) { & $walk $child $own }
        }
        & $walk $xml.DocumentElement ''
        return $result.ToArray()
    }

    $content = [string](Get-Content -LiteralPath $Path -Raw -Encoding UTF8 -ErrorAction Stop)
    if ($Format -eq 'json') {
        $walk = {
            param($Node, [string]$Section, [string]$Name)
            if ($Node -is [System.Management.Automation.PSCustomObject]) {
                $own = if ($Name) { "$Section/$Name".TrimStart('/') } else { $Section }
                foreach ($property in $Node.PSObject.Properties) { & $walk $property.Value $own $property.Name }
            } elseif ($Node -is [array]) {
                foreach ($item in $Node) { & $walk $item $Section $Name }
            } else { & $add $Section $Name ([string]$Node) }
        }
        if ($content.Trim()) { & $walk ($content | ConvertFrom-Json -ErrorAction Stop) '' '' }
        return $result.ToArray()
    }

    if ($Format -eq 'nginx') {
        $sections = [System.Collections.Generic.List[string]]::new()
        $words = [System.Collections.Generic.List[string]]::new()
        foreach ($match in [regex]::Matches($content, '(?<!\S)#[^\n]*|"(?:\\.|[^"\\])*"|''(?:\\.|[^''\\])*''|[;{}]|(?:\$\{\w+\}|[^\s;{}"''])+')) {
            $token = $match.Value
            if ($token.StartsWith('#')) { continue }
            if ($token -eq '{') {
                $sections.Add($words -join ' ')
                $words.Clear()
            } elseif ($token -eq '}') {
                if ($sections.Count -gt 0) { $sections.RemoveAt($sections.Count - 1) }
                $words.Clear()
            } elseif ($token -eq ';') {
                if ($words.Count -gt 0) { & $add ($sections -join ' > ') $words[0] (@($words | Select-Object -Skip 1) -join ' ') }
                $words.Clear()
            } else { $words.Add($token) }
        }
        return $result.ToArray()
    }

    $lines = ($content -replace '\\\r?\n', ' ') -split '\r?\n'
    if ($Format -ne 'apache') { $lines = $content -split '\r?\n' }
    $sections = [System.Collections.Generic.List[string]]::new()
    $section = ''
    $yamlPath = [System.Collections.Generic.List[object]]::new()
    foreach ($line in $lines) {
        $text = $line.Trim()
        if (-not $text -or $text -match '^(#|;|---)') { continue }
        switch ($Format) {
            'apache' {
                $text = [regex]::Replace($text, '\$\{(\w+)\}', { param($m) if ($Variables.ContainsKey($m.Groups[1].Value)) { $Variables[$m.Groups[1].Value] } else { $m.Value } })
                if ($text -match '^</') {
                    if ($sections.Count -gt 0) { $sections.RemoveAt($sections.Count - 1) }
                } elseif ($text -match '^<(.+?)>?$') {
                    $sections.Add($Matches[1].Trim())
                } elseif ($text -match '^(\S+)\s*(.*)$') {
                    $name = $Matches[1]
                    $value = $Matches[2]
                    if ($name -eq 'Define' -and $value -match '^(\S+)\s+"?([^"]*)"?$') { $Variables[$Matches[1]] = $Matches[2] }
                    & $add ($sections -join ' > ') $name $value
                }
            }
            'ini' {
                if ($text -match '^\[(.+)\]') { $section = $Matches[1] }
                elseif ($text -match '^([^=]+?)\s*(?:=\s*(.*))?$') { & $add $section $Matches[1] ([string]$Matches[2] -replace '\s+[#;]\s.*$', '') }
            }
            'conf' {
                if ($text -match '^([^\s=]+)\s*(?:=\s*)?(.*)$') {
                    $name = $Matches[1]
                    $value = $Matches[2] -replace '\s+#.*$', ''
                    # sshd: Ein Match-Block gilt bis zum nächsten Match
                    if ($name -eq 'Match') { $section = "Match $value" } else { & $add $section $name $value }
                }
            }
            'yaml' {
                $indent = $line.Length - $line.TrimStart().Length
                while ($yamlPath.Count -gt 0 -and $yamlPath[$yamlPath.Count - 1].Indent -ge $indent -and -not ($text -match '^-(\s|$)' -and $yamlPath[$yamlPath.Count - 1].Indent -eq $indent)) { $yamlPath.RemoveAt($yamlPath.Count - 1) }
                $isItem = $text -match '^-(\s|$)'
                $text = $text -replace '^-\s*', ''
                $parents = @($yamlPath | ForEach-Object { $_.Name })
                if ($text -match '^([^\s:"''][^:]*?):(?:\s+(.*))?$') {
                    $name = $Matches[1]
                    $value = [string]$Matches[2] -replace '(^|\s+)#.*$', ''
                    if ($value) { & $add ($parents -join '/') $name $value }
                    else { $yamlPath.Add([PSCustomObject]@{ Indent = $indent; Name = $name }) }
                } elseif ($isItem -and $parents.Count -gt 0) {
                    & $add (@($parents | Select-Object -SkipLast 1) -join '/') $parents[-1] $text
                }
            }
        }
    }
    return $result.ToArray()
}

function Get-AuditFileVersion {
    param([string]$Path)
    try {
        $info = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($Path)
        if ($info.ProductVersion) { return $info.ProductVersion.Trim() }
        return $info.FileVersion
    } catch { return $null }
}

# Report einer Server-Anwendung: Dienst, Version, Ports und hinterlegte Konfiguration je Instanz
function Get-ServerApplicationReport {
    param([Parameter(Mandatory = $true)][string]$Id)
    try {
        $instances = @(Get-ServerApplicationInstance -Id $Id)
        if ($instances.Count -eq 0) { return @([PSCustomObject]@{"Information" = "Anwendung nicht gefunden"}) }
        $overview = @(Get-ServerApplicationOverview -Instances $instances)
        $data = [System.Collections.Generic.List[object]]::new()
        for ($i = 0; $i -lt $instances.Count; $i++) {
            $instance = $instances[$i]
            $label = if ($instance.Service) { $instance.Service } else { $instance.Executable }
            foreach ($property in $overview[$i].PSObject.Properties) {
                $data.Add([PSCustomObject]@{ "Instanz" = $label; "Abschnitt" = "Allgemein"; "Einstellung" = $property.Name; "Wert" = [string]$property.Value; "Datei" = "" })
            }
            $format = $instance.Application.Format
            if (-not $format) { continue }

            # Eingebundene Dateien (Include) folgen nach ihrer Hauptdatei
            $queue = [System.Collections.Generic.Queue[string]]::new()
            $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
            $variables = @{}
            $files = @(Get-ServerApplicationConfigFile -Instance $instance | Where-Object { $_.Exists })
            foreach ($file in $files) { if ($seen.Add($file.Path)) { $queue.Enqueue($file.Path) } }
            while ($queue.Count -gt 0) {
                $path = $queue.Dequeue()
                try {
                    foreach ($row in @(ConvertFrom-ServerConfig -Path $path -Format $format -Variables $variables)) {
                        $data.Add([PSCustomObject]@{ "Instanz" = $label; "Abschnitt" = $row.Abschnitt; "Einstellung" = $row.Einstellung; "Wert" = $row.Wert; "Datei" = $path })
                        if ($format -notin 'apache', 'nginx' -or $row.Einstellung -notmatch '^Include(Optional)?$') { continue }
                        # Apache: relativ zu ServerRoot, nginx: relativ zum Ordner der Hauptdatei
                        $pattern = $row.Wert -replace '^["'']|["'']$', ''
                        $base = if ($format -eq 'apache') { $files[0].Home } else { $files[0].Path -replace '[\\/][^\\/]*$', '' }
                        if ($pattern -notmatch '^([a-zA-Z]:)?[\\/]') { $pattern = Join-Path $base $pattern }
                        foreach ($include in @(Get-ChildItem -Path $pattern -File -ErrorAction SilentlyContinue | Sort-Object FullName)) {
                            # Reine Zuordnungstabellen von nginx sind keine Einstellungen
                            if ($include.Name -match '^mime\.types$|_params$|^(koi|win)-') { continue }
                            if ($seen.Count -lt 200 -and $seen.Add($include.FullName)) { $queue.Enqueue($include.FullName) }
                        }
                    }
                } catch {
                    $data.Add([PSCustomObject]@{ "Instanz" = $label; "Abschnitt" = "Fehler"; "Einstellung" = "Konfiguration nicht lesbar"; "Wert" = $_.Exception.Message; "Datei" = $path })
                }
            }
        }
        return $data.ToArray()
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# Übersicht der erkannten Server-Anwendungen, eine Zeile je Instanz
function Get-ServerApplicationOverview {
    param([object[]]$Instances)
    try {
        if (-not $Instances) { $Instances = @(Get-ServerApplicationInstance) }
        if ($Instances.Count -eq 0) { return @([PSCustomObject]@{"Information" = "Keine bekannten Server-Anwendungen gefunden"}) }
        $children = @{}
        foreach ($process in @(Get-CimInstance -ClassName Win32_Process -Property ProcessId, ParentProcessId -ErrorAction SilentlyContinue)) { $children[[int]$process.ParentProcessId] += @([int]$process.ProcessId) }
        $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue)
        return $Instances | ForEach-Object {
            $instance = $_
            # Ports von Arbeits- und Kindprozessen gehören zur Instanz
            $ids = [System.Collections.Generic.HashSet[int]]::new()
            $queue = [System.Collections.Generic.Queue[int]]::new()
            foreach ($processId in $instance.ProcessIds) { $queue.Enqueue($processId) }
            while ($queue.Count -gt 0) {
                $processId = $queue.Dequeue()
                if ($ids.Add($processId)) { foreach ($child in $children[$processId]) { $queue.Enqueue($child) } }
            }
            $ports = @($listeners | Where-Object { $ids.Contains([int]$_.OwningProcess) } | Sort-Object LocalPort | ForEach-Object { "$($_.LocalAddress):$($_.LocalPort)" } | Select-Object -Unique)
            $configs = @(Get-ServerApplicationConfigFile -Instance $instance | ForEach-Object { if ($_.Exists) { $_.Path } else { "$($_.Path) (nicht gefunden)" } })
            [PSCustomObject]@{
                "Anwendung" = $instance.Application.Name
                "Version" = Get-AuditFileVersion -Path $instance.Executable
                "Dienst" = $instance.Service
                "Status" = $instance.Status
                "Start" = $instance.StartMode
                "Konto" = $instance.Account
                "Lauschende Ports" = $ports -join ', '
                "Programm" = $instance.Executable
                "Konfigurationsdatei" = $configs -join '; '
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# Alle Dienste, deren Programm nicht von Microsoft stammt – erfasst auch Anwendungen, die der Katalog nicht kennt
function Get-ThirdPartyServices {
    try {
        $rows = foreach ($service in @(Get-CimInstance -ClassName Win32_Service -ErrorAction Stop)) {
            $path = [Environment]::ExpandEnvironmentVariables([string]$service.PathName)
            $executable = if ($path -match '^\s*"([^"]+)"') { $Matches[1] } elseif ($path -match '^\s*(.+?\.exe)(\s|$)') { $Matches[1] } else { $path.Trim() }
            if (-not $executable) { continue }
            $company = $null
            $version = $null
            try {
                $info = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($executable)
                $company = [string]$info.CompanyName
                $version = $info.ProductVersion
            } catch { Write-Verbose "$executable nicht lesbar: $($_.Exception.Message)" }
            if ($company -match '^Microsoft') { continue }
            [PSCustomObject]@{
                "Dienst" = $service.Name; "Display" = $service.DisplayName; "Hersteller" = if ($company) { $company } else { "Unbekannt" }; "Version" = $version
                "Status" = $service.State; "Start" = $service.StartMode; "Konto" = $service.StartName; "Programm" = $executable
            }
        }
        if (@($rows).Count -eq 0) { return @([PSCustomObject]@{"Information" = "Keine Dienste anderer Hersteller gefunden"}) }
        return @($rows | Sort-Object Hersteller, Dienst)
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

# Konfiguration der SQL-Server-Instanzen aus der Registry (ohne Anmeldung an der Datenbank)
function Get-SQLServerConfiguration {
    try {
        $base = 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server'
        $names = Get-Item -LiteralPath "$base\Instance Names\SQL" -ErrorAction SilentlyContinue
        if ($null -eq $names) { return @([PSCustomObject]@{"Information" = "Keine Datenbankmodul-Instanz gefunden"}) }
        return @($names.GetValueNames()) | ForEach-Object {
            $key = "$base\$($names.GetValue($_))"
            $network = "$key\MSSQLServer\SuperSocketNetLib"
            $loginMode = Get-AuditRegistryValue -Path "$key\MSSQLServer" -Name 'LoginMode'
            $forceEncryption = Get-AuditRegistryValue -Path $network -Name 'ForceEncryption'
            $tcpEnabled = Get-AuditRegistryValue -Path "$network\Tcp" -Name 'Enabled'
            [PSCustomObject]@{
                "Instanz" = $_
                "Edition" = Get-AuditRegistryValue -Path "$key\Setup" -Name 'Edition'
                "Version" = Get-AuditRegistryValue -Path "$key\Setup" -Name 'PatchLevel'
                "Authentifizierung" = switch ($loginMode) { 1 { "Windows" } 2 { "SQL Server und Windows" } default { "Unbekannt" } }
                "TCP aktiv" = if ($tcpEnabled -eq 1) { "Ja" } else { "Nein" }
                "TCP-Port" = Get-AuditRegistryValue -Path "$network\Tcp\IPAll" -Name 'TcpPort'
                "Dynamischer Port" = Get-AuditRegistryValue -Path "$network\Tcp\IPAll" -Name 'TcpDynamicPorts'
                "Verschlüsselung erzwungen" = if ($forceEncryption -eq 1) { "Ja" } else { "Nein" }
                "Datenordner" = Get-AuditRegistryValue -Path "$key\Setup" -Name 'SQLDataRoot'
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-SQLServerInfo {
    try {
        # Standard- und benannte Instanzen (MSSQLSERVER / MSSQL$<Instanz>) inkl. Agent, Browser, SSRS/SSAS/SSIS
        $services = @(Get-Service -Name "MSSQLSERVER", 'MSSQL$*', "SQLSERVERAGENT", 'SQLAgent$*', "SQLBrowser", "SQLWriter", "ReportServer*", "SQLServerReportingServices", "MSSQLServerOLAPService", 'MSOLAP$*', "MsDtsServer*" -ErrorAction SilentlyContinue | Sort-Object Name)
        if ($services.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "SQL Server nicht installiert"})
        }
        return $services | ForEach-Object { [PSCustomObject]@{"Service" = $_.Name; "DisplayName" = $_.DisplayName; "Status" = [string]$_.Status; "StartType" = [string]$_.StartType} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ExchangeServerInfo {
    try {
        $exService = Get-Service -Name MSExchangeServiceHost -ErrorAction SilentlyContinue
        if ($null -eq $exService) {
            return @([PSCustomObject]@{"Information" = "Exchange Server nicht installiert"})
        }
        
        $data = @(
            [ordered]@{"Component" = "Exchange Service Host"; "Status" = $exService.Status},
            [ordered]@{"Component" = "Information Store"; "Status" = (Get-Service -Name MSExchangeIS -ErrorAction SilentlyContinue).Status},
            [ordered]@{"Component" = "Transport"; "Status" = (Get-Service -Name MSExchangeTransport -ErrorAction SilentlyContinue).Status}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-SharePointInfo {
    try {
        $spService = Get-Service -Name SPAdminV4 -ErrorAction SilentlyContinue
        if ($null -eq $spService) {
            return @([PSCustomObject]@{"Information" = "SharePoint nicht installiert"})
        }
        
        $data = @(
            [ordered]@{"Service" = "SP Admin"; "Status" = $spService.Status},
            [ordered]@{"Service" = "SP Timer"; "Status" = (Get-Service -Name SPTimerV4 -ErrorAction SilentlyContinue).Status}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-DomainControllerHealth {
    try {
        if ($null -eq (Get-Command dcdiag.exe -ErrorAction SilentlyContinue)) {
            return @([PSCustomObject]@{"Information" = "dcdiag nicht verfügbar (kein Domänencontroller bzw. RSAT AD DS nicht installiert)"})
        }
        # Ergebniszeilen beginnen mit Punkten: "......... DC1 passed test Connectivity" bzw. "... hat den Test ... bestanden."
        $output = & dcdiag.exe 2>&1
        # dcdiag bricht lange Zeilen um: Folgezeilen bis zum Ergebniswort anhängen, sonst fehlt "passed/failed" bzw. "(nicht) bestanden"
        $verdict = '\b(passed|failed|bestanden)\b'
        $data = [System.Collections.Generic.List[object]]::new()
        $lines = @($output | ForEach-Object { [string]$_ })
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -notmatch '^\s*\.{3,}\s*(.+?)\s*$') { continue }
            $text = $Matches[1]
            for ($next = 1; $next -le 2 -and $text -notmatch $verdict -and ($i + $next) -lt $lines.Count; $next++) {
                $follow = $lines[$i + $next].Trim()
                if (-not $follow -or $follow -match '^\.{3,}') { break }
                $text = "$text $follow"
            }
            $result = if ($text -match 'failed|nicht bestanden') { "Fehler" } elseif ($text -match 'passed|bestanden') { "OK" } else { "Info" }
            $data.Add([PSCustomObject]@{"Ergebnis" = $result; "Test" = $text})
        }
        if ($data.Count -eq 0) {
            return @([PSCustomObject]@{"Ergebnis" = "Info"; "Test" = (($output | Select-Object -Last 5) -join " ").Trim()})
        }
        return $data
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-FirewallProfiles {
    try {
        $profiles = Get-NetFirewallProfile -All -ErrorAction Stop
        if ($null -eq $profiles) {
            return @([PSCustomObject]@{"Information" = "Firewall Status nicht verfügbar"})
        }
        # Enabled ist ein GpoBoolean (True/False/NotConfigured)
        return $profiles | ForEach-Object { [PSCustomObject]@{"Profile" = $_.Name; "Enabled" = switch ([string]$_.Enabled) { "True" {"Ja"} "False" {"Nein"} default {"Nicht konfiguriert"} }; "DefaultInbound" = [string]$_.DefaultInboundAction; "DefaultOutbound" = [string]$_.DefaultOutboundAction; "LogBlocked" = [string]$_.LogBlocked} }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-WindowsDefender {
    try {
        $defender = Get-Service -Name WinDefend -ErrorAction SilentlyContinue
        if ($null -eq $defender) {
            return @([PSCustomObject]@{"Information" = "Microsoft Defender nicht verfügbar"})
        }
        $status = Get-MpComputerStatus -ErrorAction SilentlyContinue
        if ($null -eq $status) {
            return @(
                [PSCustomObject]@{"Component" = "Service Status"; "Status" = [string]$defender.Status},
                [PSCustomObject]@{"Component" = "Details"; "Status" = "Nicht abrufbar (Defender inaktiv, z.B. wegen eines anderen Virenschutzes)"}
            )
        }
        $data = @(
            [ordered]@{"Component" = "Service Status"; "Status" = [string]$defender.Status},
            [ordered]@{"Component" = "Antivirus"; "Status" = if ($status.AntivirusEnabled) {"Aktiviert"} else {"Deaktiviert"}},
            [ordered]@{"Component" = "Real-time Protection"; "Status" = if ($status.RealTimeProtectionEnabled) {"Aktiviert"} else {"Deaktiviert"}},
            [ordered]@{"Component" = "Betriebsmodus"; "Status" = [string]$status.AMRunningMode},
            [ordered]@{"Component" = "Manipulationsschutz"; "Status" = if ($status.IsTamperProtected) {"Aktiviert"} else {"Deaktiviert"}},
            [ordered]@{"Component" = "Signature Version"; "Status" = $status.AntivirusSignatureVersion},
            [ordered]@{"Component" = "Definitions Update"; "Status" = [string]$status.AntivirusSignatureLastUpdated},
            [ordered]@{"Component" = "Last Quick Scan"; "Status" = [string]$status.QuickScanEndTime},
            [ordered]@{"Component" = "Last Full Scan"; "Status" = [string]$status.FullScanEndTime}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-UserAccountControl {
    try {
        $uac = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -ErrorAction Stop
        $adminPrompt = switch ($uac.ConsentPromptBehaviorAdmin) {
            0 {"Ohne Nachfrage erhöhen"}
            1 {"Anmeldeinformationen (sicherer Desktop)"}
            2 {"Zustimmung (sicherer Desktop)"}
            3 {"Anmeldeinformationen"}
            4 {"Zustimmung"}
            5 {"Zustimmung für Nicht-Windows-Binärdateien (Standard)"}
            default {[string]$uac.ConsentPromptBehaviorAdmin}
        }
        $data = @(
            [ordered]@{"Setting" = "User Account Control (EnableLUA)"; "Status" = if ($uac.EnableLUA -eq 1) {"Aktiviert"} else {"Deaktiviert"}},
            [ordered]@{"Setting" = "Eingabeaufforderung für Administratoren"; "Status" = $adminPrompt},
            [ordered]@{"Setting" = "Sicherer Desktop"; "Status" = if ($uac.PromptOnSecureDesktop -eq 0) {"Deaktiviert"} else {"Aktiviert"}},
            [ordered]@{"Setting" = "Admin-Genehmigungsmodus für integriertes Administratorkonto"; "Status" = if ($uac.FilterAdministratorToken -eq 1) {"Aktiviert"} else {"Deaktiviert"}}
        )
        return $data | ForEach-Object { [PSCustomObject]$_ }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-LocalAdministrators {
    try {
        if ((Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2) {
            return @([PSCustomObject]@{"Information" = "Domänencontroller haben keine lokalen Gruppen - siehe 'Domain Admins'"})
        }
        $groupName = (New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544')).Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
        $localUsers = @{}
        foreach ($user in @(Get-CimInstance -ClassName Win32_UserAccount -Filter "LocalAccount=True" -ErrorAction SilentlyContinue)) { $localUsers[$user.SID] = $user }
        return @(Get-AuditLocalGroupMember -GroupName $groupName) | ForEach-Object {
            $local = $localUsers[$_.SID]
            $rating = if ($_.SID -like 'S-1-5-21-*-500' -and $null -ne $local) {
                if ($local.Disabled) { "OK" } else { "Prüfen: integriertes Administratorkonto aktiv" }
            } elseif ($_.SID -in @('S-1-1-0', 'S-1-5-11', 'S-1-5-32-545') -or $_.SID -match '^S-1-5-21-.*-(513|515)$') {
                "Risiko: Standardbenutzer sind Administratoren"
            } elseif ($_.SID -like 'S-1-5-21-*-512') {
                "OK (Standard bei Domänenmitgliedern)"
            } elseif ($_.Name -match '^S-1-5-21-') {
                "Prüfen: verwaiste SID"
            } else { "Prüfen" }
            [PSCustomObject]@{
                "Name"      = $_.Name
                "Typ"       = if ($_.Class -eq 'Group') { "Gruppe" } else { "Benutzer" }
                "Herkunft"  = if ($null -ne $local) { "Lokal" } else { "Domäne / integriert" }
                "Aktiv"     = if ($null -eq $local) { "" } elseif ($local.Disabled) { "Nein" } else { "Ja" }
                "SID"       = $_.SID
                "Bewertung" = $rating
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-CredentialProtection {
    try {
        $lsa = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
        $winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
        $isDC = (Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2

        $value = Get-AuditRegistryValue -Path $lsa -Name 'RunAsPPL'
        New-AuditCheck "LSA-Schutz (RunAsPPL)" $value "1 oder 2" $(if ($value -in 1, 2) { "OK" } else { "Prüfen" })

        $value = Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest' -Name 'UseLogonCredential'
        New-AuditCheck "WDigest-Klartextkennwörter im Speicher" $value "0 oder nicht konfiguriert" $(if ($value -eq 1) { "Risiko" } else { "OK" })

        $value = Get-AuditRegistryValue -Path $lsa -Name 'LmCompatibilityLevel'
        $level = if ($null -eq $value) { 3 } else { [int]$value }
        New-AuditCheck "LAN-Manager-Authentifizierungsebene" $(if ($null -eq $value) { "Nicht konfiguriert (Standard 3)" } else { $value }) "5 (nur NTLMv2, LM und NTLM verweigern)" $(if ($level -ge 5) { "OK" } elseif ($level -ge 3) { "Prüfen" } else { "Risiko" })

        $value = Get-AuditRegistryValue -Path $lsa -Name 'NoLMHash'
        New-AuditCheck "LM-Hash nicht speichern" $value "1 oder nicht konfiguriert" $(if ($null -ne $value -and $value -eq 0) { "Risiko" } else { "OK" })

        $value = Get-AuditRegistryValue -Path $lsa -Name 'RestrictAnonymousSAM'
        New-AuditCheck "Anonyme Aufzählung von SAM-Konten verhindern" $value "1 oder nicht konfiguriert" $(if ($null -ne $value -and $value -eq 0) { "Risiko" } else { "OK" })

        $value = Get-AuditRegistryValue -Path $lsa -Name 'RestrictAnonymous'
        New-AuditCheck "Anonyme Aufzählung von Konten und Freigaben verhindern" $value "1" $(if ($value -ge 1) { "OK" } else { "Prüfen" })

        $value = Get-AuditRegistryValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'LocalAccountTokenFilterPolicy'
        New-AuditCheck "Volle Adminrechte lokaler Konten über das Netzwerk" $value "0 oder nicht konfiguriert" $(if ($value -eq 1) { "Risiko" } else { "OK" })

        $value = Get-AuditRegistryValue -Path $winlogon -Name 'CachedLogonsCount'
        $cached = if ($null -eq $value) { 10 } else { [int]$value }
        New-AuditCheck "Zwischengespeicherte Domänenanmeldungen" $cached "höchstens 4" $(if ($cached -le 4 -or $isDC) { "OK" } else { "Prüfen" })

        # Kennwort nur auf Vorhandensein prüfen - der Wert wird nie ausgegeben
        $autoLogon = [string](Get-AuditRegistryValue -Path $winlogon -Name 'AutoAdminLogon') -eq '1'
        $hasPassword = -not [string]::IsNullOrEmpty([string](Get-AuditRegistryValue -Path $winlogon -Name 'DefaultPassword'))
        New-AuditCheck "Automatische Anmeldung" $(if ($autoLogon) { "Aktiviert" } else { "Deaktiviert" }) "Deaktiviert" $(if ($autoLogon) { "Risiko" } else { "OK" })
        New-AuditCheck "Klartextkennwort in Winlogon (DefaultPassword)" $(if ($hasPassword) { "Vorhanden" } else { "Nicht vorhanden" }) "Nicht vorhanden" $(if ($hasPassword) { "Risiko" } else { "OK" })

        $deviceGuard = Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction SilentlyContinue
        if ($null -ne $deviceGuard) {
            $vbs = $deviceGuard.VirtualizationBasedSecurityStatus -eq 2
            $credentialGuard = @($deviceGuard.SecurityServicesRunning) -contains 1
            $hvci = @($deviceGuard.SecurityServicesRunning) -contains 2
            New-AuditCheck "Virtualisierungsbasierte Sicherheit (VBS)" $(if ($vbs) { "Aktiv" } else { "Nicht aktiv" }) "Aktiv" $(if ($vbs) { "OK" } else { "Prüfen" })
            if ($isDC) {
                New-AuditCheck "Credential Guard" $(if ($credentialGuard) { "Aktiv" } else { "Nicht aktiv" }) "Auf Domänencontrollern nicht empfohlen" "Info"
            } else {
                New-AuditCheck "Credential Guard" $(if ($credentialGuard) { "Aktiv" } else { "Nicht aktiv" }) "Aktiv" $(if ($credentialGuard) { "OK" } else { "Prüfen" })
            }
            New-AuditCheck "Speicherintegrität (HVCI)" $(if ($hvci) { "Aktiv" } else { "Nicht aktiv" }) "Aktiv" $(if ($hvci) { "OK" } else { "Prüfen" })
        }

        $secureBoot = try { if (Confirm-SecureBootUEFI -ErrorAction Stop) { "Aktiviert" } else { "Deaktiviert" } } catch [System.PlatformNotSupportedException] { "Nicht unterstützt (BIOS)" } catch { "Nicht ermittelbar" }
        New-AuditCheck "Secure Boot" $secureBoot "Aktiviert" $(if ($secureBoot -eq "Aktiviert") { "OK" } else { "Prüfen" })
        $tpm = try { Get-Tpm -ErrorAction Stop } catch { $null }
        New-AuditCheck "TPM" $(if ($null -eq $tpm) { "Nicht ermittelbar" } elseif ($tpm.TpmPresent -and $tpm.TpmReady) { "Bereit" } elseif ($tpm.TpmPresent) { "Vorhanden, nicht bereit" } else { "Nicht vorhanden" }) "Bereit" $(if ($null -ne $tpm -and $tpm.TpmPresent -and $tpm.TpmReady) { "OK" } else { "Prüfen" })
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-SmbSecurity {
    try {
        $yesNo = { param($v) if ($v) { "Ja" } else { "Nein" } }
        $server = Get-SmbServerConfiguration -ErrorAction Stop
        $client = Get-SmbClientConfiguration -ErrorAction Stop
        New-AuditCheck "SMBv1 (Server)" (& $yesNo $server.EnableSMB1Protocol) "Nein" $(if ($server.EnableSMB1Protocol) { "Risiko" } else { "OK" })
        $smb1Client = Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\mrxsmb10' -Name 'Start'
        $smb1ClientActive = $null -ne $smb1Client -and $smb1Client -ne 4
        New-AuditCheck "SMBv1 (Client)" (& $yesNo $smb1ClientActive) "Nein" $(if ($smb1ClientActive) { "Risiko" } else { "OK" })
        New-AuditCheck "SMB 2/3 (Server)" (& $yesNo $server.EnableSMB2Protocol) "Ja" $(if ($server.EnableSMB2Protocol) { "OK" } else { "Prüfen" })
        New-AuditCheck "Signierung erforderlich (Server)" (& $yesNo $server.RequireSecuritySignature) "Ja" $(if ($server.RequireSecuritySignature) { "OK" } else { "Risiko" })
        New-AuditCheck "Signierung erforderlich (Client)" (& $yesNo $client.RequireSecuritySignature) "Ja" $(if ($client.RequireSecuritySignature) { "OK" } else { "Prüfen" })
        New-AuditCheck "Verschlüsselung für alle Freigaben" (& $yesNo $server.EncryptData) "Ja, wenn alle Clients SMB 3 unterstützen" $(if ($server.EncryptData) { "OK" } else { "Info" })
        New-AuditCheck "Unverschlüsselten Zugriff ablehnen" (& $yesNo $server.RejectUnencryptedAccess) "Ja" $(if ($server.RejectUnencryptedAccess) { "OK" } else { "Info" })
        New-AuditCheck "Unsichere Gastanmeldungen (Client)" (& $yesNo $client.EnableInsecureGuestLogons) "Nein" $(if ($client.EnableInsecureGuestLogons) { "Risiko" } else { "OK" })

        foreach ($share in @(Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { $_.EncryptData -and -not $_.Special })) {
            New-AuditCheck "Verschlüsselte Freigabe" $share.Name "" "Info"
        }

        $llmnr = Get-AuditRegistryValue -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' -Name 'EnableMulticast'
        New-AuditCheck "LLMNR (Namensauflösung per Multicast)" $(if ($null -ne $llmnr -and $llmnr -eq 0) { "Deaktiviert" } else { "Aktiviert" }) "Deaktiviert" $(if ($null -ne $llmnr -and $llmnr -eq 0) { "OK" } else { "Risiko" })
        foreach ($adapter in @(Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" -ErrorAction SilentlyContinue)) {
            $state = switch ([string]$adapter.TcpipNetbiosOptions) { '1' { "Aktiviert" } '2' { "Deaktiviert" } default { "Standard (DHCP-Einstellung, sonst aktiviert)" } }
            New-AuditCheck "NetBIOS über TCP/IP: $($adapter.Description)" $state "Deaktiviert" $(if ($state -eq "Deaktiviert") { "OK" } else { "Prüfen" })
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-TlsSettings {
    try {
        $build = [Environment]::OSVersion.Version.Build
        $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols'
        foreach ($protocol in @('SSL 2.0', 'SSL 3.0', 'TLS 1.0', 'TLS 1.1', 'TLS 1.2', 'TLS 1.3')) {
            $outdated = $protocol -notin @('TLS 1.2', 'TLS 1.3')
            # Betriebssystem-Standard ohne Registrywert: SSL seit Server 2016 aus, TLS 1.0/1.1 seit Server 2025 aus, TLS 1.3 ab Server 2022
            $default = switch ($protocol) {
                'SSL 2.0' { $false }
                'SSL 3.0' { $build -lt 14393 }
                'TLS 1.2' { $true }
                'TLS 1.3' { $build -ge 20348 }
                default   { $build -lt 26100 }
            }
            foreach ($role in @('Server', 'Client')) {
                $enabled = Get-AuditRegistryValue -Path "$base\$protocol\$role" -Name 'Enabled'
                $disabledByDefault = Get-AuditRegistryValue -Path "$base\$protocol\$role" -Name 'DisabledByDefault'
                $configured = $null -ne $enabled -or $null -ne $disabledByDefault
                $active = if ($null -ne $enabled) { $enabled -ne 0 } elseif ($null -ne $disabledByDefault) { $disabledByDefault -eq 0 } else { $default }
                $rating = if ($outdated) { if ($active) { "Risiko" } else { "OK" } } elseif ($active) { "OK" } elseif ($protocol -eq 'TLS 1.3') { "Info" } else { "Risiko" }
                New-AuditCheck "$protocol ($role)" "$(if ($active) { 'Aktiv' } else { 'Inaktiv' })$(if (-not $configured) { ' (Windows-Standard)' })" $(if ($outdated) { "Inaktiv" } else { "Aktiv" }) $rating
            }
        }
        foreach ($entry in @(
                @{ Name = '.NET Framework 4 (64 Bit)'; Path = 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319' },
                @{ Name = '.NET Framework 4 (32 Bit)'; Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319' })) {
            foreach ($valueName in @('SchUseStrongCrypto', 'SystemDefaultTlsVersions')) {
                $value = Get-AuditRegistryValue -Path $entry.Path -Name $valueName
                New-AuditCheck "$($entry.Name): $valueName" $value "1" $(if ($value -eq 1) { "OK" } elseif ($null -eq $value) { "Info" } else { "Prüfen" })
            }
        }
        if (Get-Command Get-TlsCipherSuite -ErrorAction SilentlyContinue) {
            foreach ($suite in @(Get-TlsCipherSuite -ErrorAction SilentlyContinue)) {
                $weak = $suite.Name -match 'RC4|3DES|_DES_|NULL|EXPORT|MD5'
                $noForwardSecrecy = $suite.Name -match '^TLS_RSA_'
                New-AuditCheck "Cipher Suite" $suite.Name "ECDHE/DHE mit AES-GCM" $(if ($weak) { "Risiko" } elseif ($noForwardSecrecy) { "Prüfen" } else { "OK" })
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-RemoteAccessSecurity {
    try {
        $policy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
        $rdpTcp = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp'
        # Gruppenrichtlinie hat Vorrang vor der lokalen Einstellung
        $read = {
            param($Name, $Path)
            $value = Get-AuditRegistryValue -Path $policy -Name $Name
            if ($null -eq $value) { $value = Get-AuditRegistryValue -Path $Path -Name $Name }
            $value
        }
        $rdpEnabled = (& $read 'fDenyTSConnections' 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server') -eq 0
        New-AuditCheck "Remotedesktop" $(if ($rdpEnabled) { "Aktiviert" } else { "Deaktiviert" }) "Nur wenn benötigt" "Info"
        $nla = & $read 'UserAuthentication' $rdpTcp
        New-AuditCheck "RDP: Authentifizierung auf Netzwerkebene (NLA)" $(if ($nla -eq 1) { "Aktiviert" } else { "Deaktiviert" }) "Aktiviert" $(if ($nla -eq 1) { "OK" } elseif ($rdpEnabled) { "Risiko" } else { "Prüfen" })
        $layer = & $read 'SecurityLayer' $rdpTcp
        New-AuditCheck "RDP: Sicherheitsstufe" $(switch ([string]$layer) { '0' { "RDP" } '1' { "Aushandeln" } '2' { "TLS" } default { $layer } }) "TLS" $(switch ([string]$layer) { '2' { "OK" } '0' { "Risiko" } default { "Prüfen" } })
        $encryption = & $read 'MinEncryptionLevel' $rdpTcp
        New-AuditCheck "RDP: Verschlüsselungsstufe" $(switch ([string]$encryption) { '1' { "Niedrig" } '2' { "Clientkompatibel" } '3' { "Hoch" } '4' { "FIPS" } default { $encryption } }) "Hoch" $(if ($encryption -ge 3) { "OK" } else { "Prüfen" })
        New-AuditCheck "RDP: Port" (Get-AuditRegistryValue -Path $rdpTcp -Name 'PortNumber') "" "Info"
        $idle = Get-AuditRegistryValue -Path $policy -Name 'MaxIdleTime'
        New-AuditCheck "RDP: Leerlaufzeitlimit" $(if ($idle -gt 0) { "$([math]::Round($idle / 60000)) Minuten" } else { "Kein Limit" }) "Limit gesetzt" $(if ($idle -gt 0) { "OK" } else { "Prüfen" })
        $restrictedAdmin = Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name 'DisableRestrictedAdmin'
        New-AuditCheck "RDP: Restricted Admin / Remote Credential Guard annehmen" $(if ($null -ne $restrictedAdmin -and $restrictedAdmin -eq 0) { "Aktiviert" } else { "Deaktiviert" }) "Abhängig vom Adminkonzept" "Info"

        if ((Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -ne 2) {
            $groupName = (New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-555')).Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
            foreach ($member in @(Get-AuditLocalGroupMember -GroupName $groupName)) {
                $broad = $member.SID -in @('S-1-1-0', 'S-1-5-11', 'S-1-5-32-545') -or $member.SID -match '^S-1-5-21-.*-513$'
                New-AuditCheck "RDP: Mitglied von '$groupName'" $member.Name "Nur benötigte Gruppen" $(if ($broad) { "Risiko" } else { "Prüfen" })
            }
        }

        $winrm = Get-Service -Name WinRM -ErrorAction SilentlyContinue
        New-AuditCheck "WinRM: Dienst" $(if ($null -eq $winrm) { "Nicht vorhanden" } else { [string]$winrm.Status }) "" "Info"
        # Das Laufwerk WSMan: ist nur bei laufendem Dienst lesbar
        if ($null -ne $winrm -and [string]$winrm.Status -eq 'Running') {
            foreach ($check in @(
                    @{ Name = 'WinRM: Standardauthentifizierung (Dienst)'; Path = 'WSMan:\localhost\Service\Auth\Basic' },
                    @{ Name = 'WinRM: Unverschlüsselter Datenverkehr (Dienst)'; Path = 'WSMan:\localhost\Service\AllowUnencrypted' },
                    @{ Name = 'WinRM: CredSSP (Dienst)'; Path = 'WSMan:\localhost\Service\Auth\CredSSP' },
                    @{ Name = 'WinRM: Unverschlüsselter Datenverkehr (Client)'; Path = 'WSMan:\localhost\Client\AllowUnencrypted' })) {
                $value = [string](Get-Item -Path $check.Path -ErrorAction SilentlyContinue).Value
                New-AuditCheck $check.Name $value "false" $(if ($value -eq 'true') { "Risiko" } elseif ($value) { "OK" } else { "Info" })
            }
            $trusted = [string](Get-Item -Path 'WSMan:\localhost\Client\TrustedHosts' -ErrorAction SilentlyContinue).Value
            New-AuditCheck "WinRM: TrustedHosts" $trusted "Nicht konfiguriert" $(if ($trusted -eq '*') { "Risiko" } elseif ($trusted) { "Prüfen" } else { "OK" })
            foreach ($listener in @(Get-ChildItem -Path 'WSMan:\localhost\Listener' -ErrorAction SilentlyContinue)) {
                New-AuditCheck "WinRM: Listener" ($listener.Keys -join ', ') "" "Info"
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-ServiceSecurity {
    try {
        $broadSids = @('S-1-1-0', 'S-1-5-11', 'S-1-5-32-545', 'S-1-5-4')
        # Schreiben, Anfügen, Löschen, Berechtigungen ändern, Besitz übernehmen, GENERIC_WRITE, GENERIC_ALL
        $writeMask = 0x2 -bor 0x4 -bor 0x10000 -bor 0x40000 -bor 0x80000 -bor 0x40000000 -bor 0x10000000
        $writable = @{}
        $order = @{ "Risiko" = 1; "Prüfen" = 2; "OK" = 3 }
        $rows = foreach ($service in @(Get-CimInstance -ClassName Win32_Service -ErrorAction Stop)) {
            $path = [string]$service.PathName
            $executable = if ($path -match '^\s*"([^"]+)"') { $Matches[1] } elseif ($path -match '^\s*(.+?\.exe)(\s|$)') { $Matches[1] } else { $path.Trim() }
            $findings = @()
            $rating = "OK"

            $account = [string]$service.StartName
            $builtIn = $account -eq '' -or $account -eq 'LocalSystem' -or $account -match '^(NT AUTHORITY|NT-AUTORIT.T|NT SERVICE)\\' -or $account.EndsWith('$')
            if (-not $builtIn) {
                $findings += "Benutzerkonto als Dienstkonto (besser: gMSA)"
                $rating = "Prüfen"
            }
            if ($path -notmatch '^\s*"' -and $executable -match '\s' -and $executable -match '\.exe$') {
                $findings += "Dienstpfad mit Leerzeichen ohne Anführungszeichen"
                $rating = "Risiko"
            }
            if ($executable -and -not $writable.ContainsKey($executable)) {
                $writable[$executable] = $false
                try {
                    if (Test-Path -LiteralPath $executable -PathType Leaf) {
                        $rules = (Get-Acl -LiteralPath $executable -ErrorAction Stop).GetAccessRules($true, $true, [System.Security.Principal.SecurityIdentifier])
                        $writable[$executable] = @($rules | Where-Object { [string]$_.AccessControlType -eq 'Allow' -and $_.IdentityReference.Value -in $broadSids -and ([int64]$_.FileSystemRights -band $writeMask) -ne 0 }).Count -gt 0
                    }
                } catch {
                    Write-Verbose "Berechtigungen von $executable nicht lesbar: $($_.Exception.Message)"
                }
            }
            if ($executable -and $writable[$executable]) {
                $findings += "Programmdatei für Standardbenutzer änderbar"
                $rating = "Risiko"
            }
            [PSCustomObject]@{
                "Name"      = $service.Name
                "Display"   = $service.DisplayName
                "Status"    = $service.State
                "Start"     = $service.StartMode
                "Konto"     = $account
                "Pfad"      = $path
                "Bewertung" = $rating
                "Befund"    = $findings -join "; "
            }
        }
        return @($rows | Sort-Object @{ Expression = { $order[$_.Bewertung] } }, Name)
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-AutostartEntries {
    try {
        $entry = {
            param($Source, $Name, $Command, $Rating = 'Info')
            [PSCustomObject]@{ "Quelle" = $Source; "Name" = $Name; "Befehl" = $Command; "Bewertung" = $Rating }
        }
        $runKeys = @(
            'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce',
            'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer\Run'
        )
        # Angemeldete Benutzer: nur geladene Profile sind lesbar
        foreach ($hive in @(Get-ChildItem -Path 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-(5-21|12-1)-[\d-]+$' })) {
            $runKeys += "Registry::HKEY_USERS\$($hive.PSChildName)\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
            $runKeys += "Registry::HKEY_USERS\$($hive.PSChildName)\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce"
        }
        foreach ($path in $runKeys) {
            $key = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
            if ($null -eq $key) { continue }
            foreach ($valueName in $key.GetValueNames()) {
                $command = [string]$key.GetValue($valueName)
                if (-not $command) { continue }
                # Start aus Temp-, Benutzer- oder Netzwerkpfaden bzw. verschleierte Aufrufe sind auffällig
                $suspicious = $command -match '\\(Temp|AppData|Users\\Public)\\|^\s*"?\\\\|-e(nc|ncodedcommand)?\s+[A-Za-z0-9+/=]{40,}|mshta|regsvr32|https?://'
                & $entry ($path -replace '^Registry::HKEY_USERS', 'HKU' -replace '^HKLM:', 'HKLM') $valueName $command $(if ($suspicious) { "Prüfen" } else { "Info" })
            }
        }

        $folders = @([Environment]::GetFolderPath('CommonStartup'))
        $folders += @(Get-CimInstance -ClassName Win32_UserProfile -Filter "Special=False" -ErrorAction SilentlyContinue | Where-Object { $_.LocalPath } | ForEach-Object { Join-Path -Path $_.LocalPath -ChildPath 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup' })
        foreach ($folder in $folders) {
            if (-not $folder) { continue }
            foreach ($file in @(Get-ChildItem -LiteralPath $folder -File -Force -ErrorAction SilentlyContinue | Where-Object Name -ne 'desktop.ini')) {
                & $entry $folder $file.Name $file.FullName "Prüfen"
            }
        }

        $winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
        $shell = [string](Get-AuditRegistryValue -Path $winlogon -Name 'Shell')
        & $entry 'Winlogon' 'Shell' $shell $(if ($shell -match '^(explorer\.exe)?$') { "OK" } else { "Risiko" })
        $userInit = [string](Get-AuditRegistryValue -Path $winlogon -Name 'Userinit')
        & $entry 'Winlogon' 'Userinit' $userInit $(if ($userInit -match '^([a-z]:\\windows\\system32\\)?userinit\.exe,?\s*$') { "OK" } else { "Risiko" })
        $windowsKey = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows'
        $appInit = [string](Get-AuditRegistryValue -Path $windowsKey -Name 'AppInit_DLLs')
        if ($appInit.Trim()) {
            & $entry 'AppInit_DLLs' 'AppInit_DLLs' $appInit $(if ((Get-AuditRegistryValue -Path $windowsKey -Name 'LoadAppInit_DLLs') -eq 1) { "Risiko" } else { "Prüfen" })
        }

        foreach ($key in @(Get-ChildItem -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options' -ErrorAction SilentlyContinue)) {
            $debugger = [string]$key.GetValue('Debugger')
            if ($debugger) { & $entry 'Image File Execution Options' $key.PSChildName $debugger "Risiko" }
        }

        # Dauerhafte WMI-Ereignisabonnements werden häufig für unauffällige Persistenz genutzt
        foreach ($consumer in @(Get-CimInstance -Namespace 'root\subscription' -ClassName CommandLineEventConsumer -ErrorAction SilentlyContinue)) {
            & $entry 'WMI (CommandLineEventConsumer)' $consumer.Name "$($consumer.ExecutablePath) $($consumer.CommandLineTemplate)".Trim() "Prüfen"
        }
        foreach ($consumer in @(Get-CimInstance -Namespace 'root\subscription' -ClassName ActiveScriptEventConsumer -ErrorAction SilentlyContinue)) {
            & $entry 'WMI (ActiveScriptEventConsumer)' $consumer.Name $(if ($consumer.ScriptFileName) { $consumer.ScriptFileName } else { "Eingebettetes $($consumer.ScriptingEngine)-Skript" }) "Risiko"
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-AuditPolicySettings {
    $file = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ("auditpol_{0}.csv" -f [guid]::NewGuid().ToString('N'))
    try {
        # Die Sicherung enthält Zahlenwerte (0-3) und ist damit unabhängig von der Anzeigesprache
        $output = & auditpol.exe /backup /file:$file 2>&1
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $file)) {
            return @([PSCustomObject]@{"Fehler" = "Überwachungsrichtlinie nicht lesbar (Administratorrechte erforderlich): $(($output | Out-String).Trim())"})
        }
        $isDC = (Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2
        # Empfehlung je Unterkategorie: 1 = Erfolg, 2 = Fehler, 3 = beides
        $baseline = @{
            '0CCE9210' = 1; '0CCE9211' = 1; '0CCE9212' = 3; '0CCE9215' = 3; '0CCE9217' = 2; '0CCE921B' = 1; '0CCE921C' = 3
            '0CCE9227' = 3; '0CCE9228' = 3; '0CCE922B' = 1; '0CCE922F' = 1; '0CCE9230' = 1; '0CCE9235' = 3; '0CCE9237' = 1
            '0CCE923F' = 3; '0CCE9244' = 2; '0CCE9245' = 3; '0CCE9248' = 1
        }
        if ($isDC) {
            $baseline['0CCE9236'] = 1; $baseline['0CCE923A'] = 1; $baseline['0CCE923B'] = 3
            $baseline['0CCE923C'] = 1; $baseline['0CCE9242'] = 3
            # Über die Microsoft-Baseline (nur Fehler) hinaus auch Erfolg: 4769 und 4662 sind nötig, um Kerberoasting und DCSync zu erkennen
            $baseline['0CCE9240'] = 3
        }
        $text = @{ 0 = "Keine Überwachung"; 1 = "Erfolg"; 2 = "Fehler"; 3 = "Erfolg und Fehler" }
        # Spaltentitel sind übersetzt - deshalb Zugriff über die Position
        $lines = @(Get-Content -LiteralPath $file -ErrorAction Stop | Where-Object { $_.Trim() } | Select-Object -Skip 1)
        $rows = @($lines | ConvertFrom-Csv -Header 'Computer', 'Target', 'Subcategory', 'Guid', 'Inclusion', 'Exclusion', 'Value')
        foreach ($row in $rows) {
            if ([string]$row.Guid -notmatch '^\{?([0-9A-Fa-f]{8})-') { continue }
            $id = $Matches[1].ToUpperInvariant()
            $value = 0
            [void][int]::TryParse([string]$row.Value, [ref]$value)
            $value = $value -band 3
            $expected = $baseline[$id]
            [PSCustomObject]@{
                "Unterkategorie" = $row.Subcategory
                "Einstellung"    = $text[$value]
                "Empfohlen"      = if ($null -ne $expected) { $text[$expected] } else { "" }
                "Bewertung"      = if ($null -eq $expected) { "Info" } elseif (($value -band $expected) -eq $expected) { "OK" } else { "Prüfen" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    } finally {
        Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
    }
}

function Get-PowerShellSecurity {
    try {
        $policy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell'
        $value = Get-AuditRegistryValue -Path "$policy\ScriptBlockLogging" -Name 'EnableScriptBlockLogging'
        New-AuditCheck "Skriptblock-Protokollierung" $value "1" $(if ($value -eq 1) { "OK" } else { "Prüfen" })
        $value = Get-AuditRegistryValue -Path "$policy\ModuleLogging" -Name 'EnableModuleLogging'
        New-AuditCheck "Modulprotokollierung" $value "1" $(if ($value -eq 1) { "OK" } else { "Info" })
        $value = Get-AuditRegistryValue -Path "$policy\Transcription" -Name 'EnableTranscripting'
        New-AuditCheck "Aufzeichnung (Transcription)" $value "1, mit geschütztem Zielordner" $(if ($value -eq 1) { "OK" } else { "Info" })
        New-AuditCheck "Zielordner der Aufzeichnung" (Get-AuditRegistryValue -Path "$policy\Transcription" -Name 'OutputDirectory') "" "Info"
        $value = Get-AuditRegistryValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -Name 'ProcessCreationIncludeCmdLine_Enabled'
        New-AuditCheck "Befehlszeile in Ereignis 4688 protokollieren" $value "1" $(if ($value -eq 1) { "OK" } else { "Prüfen" })

        # PowerShell 2.0 umgeht Protokollierung und AMSI
        $v2 = "Nicht ermittelbar"
        if (Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue) {
            $feature = Get-WindowsFeature -Name 'PowerShell-V2' -ErrorAction SilentlyContinue
            $v2 = if ($null -ne $feature -and $feature.Installed) { "Installiert" } else { "Nicht installiert" }
        } else {
            $feature = Get-WindowsOptionalFeature -Online -FeatureName 'MicrosoftWindowsPowerShellV2' -ErrorAction SilentlyContinue
            $v2 = if ($null -ne $feature -and [string]$feature.State -eq 'Enabled') { "Installiert" } else { "Nicht installiert" }
        }
        New-AuditCheck "PowerShell 2.0" $v2 "Nicht installiert" $(if ($v2 -eq "Installiert") { "Risiko" } elseif ($v2 -eq "Nicht installiert") { "OK" } else { "Info" })
        foreach ($scope in @(Get-ExecutionPolicy -List -ErrorAction Stop | Where-Object { [string]$_.Scope -ne 'Process' })) {
            $executionPolicy = [string]$scope.ExecutionPolicy
            New-AuditCheck "Ausführungsrichtlinie: $($scope.Scope)" $executionPolicy "RemoteSigned oder AllSigned" $(if ($executionPolicy -in @('Unrestricted', 'Bypass')) { "Prüfen" } elseif ($executionPolicy -eq 'Undefined') { "Info" } else { "OK" })
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-EventLogSettings {
    try {
        # Mindestgrößen in MB nach Microsoft Security Baseline (Security 192 MB, sonst 32 MB)
        $logs = [ordered]@{
            'Security' = 192; 'System' = 32; 'Application' = 32
            'Microsoft-Windows-PowerShell/Operational' = 32; 'Windows PowerShell' = 0
            'Microsoft-Windows-Windows Defender/Operational' = 0; 'Microsoft-Windows-TaskScheduler/Operational' = 0
            'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational' = 0
            'Directory Service' = 0; 'DFS Replication' = 0; 'DNS Server' = 0
        }
        foreach ($name in $logs.Keys) {
            $log = Get-WinEvent -ListLog $name -ErrorAction SilentlyContinue
            if ($null -eq $log) { continue }
            $oldest = Get-WinEvent -LogName $name -Oldest -MaxEvents 1 -ErrorAction SilentlyContinue
            $sizeMB = [math]::Round($log.MaximumSizeInBytes / 1MB)
            $minimum = $logs[$name]
            [PSCustomObject]@{
                "Protokoll"        = $name
                "Aktiviert"        = if ($log.IsEnabled) { "Ja" } else { "Nein" }
                "Maximal MB"  = $sizeMB
                "Belegt MB"      = [math]::Round($log.FileSize / 1MB, 1)
                "Aufbewahrung"     = switch ([string]$log.LogMode) { 'Circular' { "Älteste überschreiben" } 'AutoBackup' { "Archivieren" } 'Retain' { "Nicht überschreiben" } default { [string]$log.LogMode } }
                "Ältestes Ereignis" = if ($null -ne $oldest) { $oldest.TimeCreated } else { $null }
                "Bewertung"        = if (-not $log.IsEnabled) { if ($minimum -gt 0) { "Prüfen: deaktiviert" } else { "Info" } } elseif ($sizeMB -lt $minimum) { "Prüfen: mindestens $minimum MB" } elseif ([string]$log.LogMode -eq 'Retain') { "Prüfen: volles Protokoll verwirft neue Ereignisse" } else { "OK" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-BitLockerStatus {
    try {
        if ($null -eq (Get-Command Get-BitLockerVolume -ErrorAction SilentlyContinue)) {
            return @([PSCustomObject]@{"Information" = "BitLocker ist nicht installiert (Feature BitLocker) - die Laufwerke sind nicht mit BitLocker verschlüsselt"})
        }
        return @(Get-BitLockerVolume -ErrorAction Stop) | ForEach-Object {
            $protected = [string]$_.ProtectionStatus -eq 'On'
            [PSCustomObject]@{
                "Laufwerk"       = $_.MountPoint
                "Typ"            = [string]$_.VolumeType
                "Status"         = [string]$_.VolumeStatus
                "Verschlüsselt %" = $_.EncryptionPercentage
                "Methode"        = [string]$_.EncryptionMethod
                "Schutz"         = if ($protected) { "Aktiv" } else { "Inaktiv" }
                # Nur die Art der Schlüsselschutzvorrichtung, nie das Wiederherstellungskennwort
                "Schlüsselschutz" = (@($_.KeyProtector | ForEach-Object { [string]$_.KeyProtectorType } | Select-Object -Unique) -join ", ")
                "Bewertung"      = if ($protected) { "OK" } elseif ($_.EncryptionPercentage -gt 0) { "Risiko: verschlüsselt, Schutz angehalten" } else { "Prüfen" }
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-LapsStatus {
    try {
        $isDC = (Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop).ProductType -eq 2
        # Reihenfolge = Vorrang: Intune (CSP), Gruppenrichtlinie, lokale Konfiguration
        $source = $null
        foreach ($candidate in @(
                @{ Name = 'Intune (CSP)'; Path = 'HKLM:\SOFTWARE\Microsoft\Policies\LAPS' },
                @{ Name = 'Gruppenrichtlinie'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\LAPS' },
                @{ Name = 'Lokale Konfiguration'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\LAPS\Config' })) {
            if ($null -ne (Get-AuditRegistryValue -Path $candidate.Path -Name 'BackupDirectory')) { $source = $candidate; break }
        }
        $legacyEnabled = (Get-AuditRegistryValue -Path 'HKLM:\SOFTWARE\Policies\Microsoft Services\AdmPwd' -Name 'AdmPwdEnabled') -eq 1
        $legacyInstalled = Test-Path -LiteralPath (Join-Path -Path $env:ProgramFiles -ChildPath 'LAPS\CSE\AdmPwd.dll')
        $active = $false
        if ($null -ne $source) {
            $directory = Get-AuditRegistryValue -Path $source.Path -Name 'BackupDirectory'
            $active = $directory -in 1, 2
            New-AuditCheck "Windows LAPS: Kennwortsicherung" $(switch ([string]$directory) { '1' { "Entra ID" } '2' { "Active Directory" } default { "Deaktiviert" } }) "Entra ID oder Active Directory" $(if ($active) { "OK" } else { "Risiko" })
            New-AuditCheck "Windows LAPS: Quelle der Einstellungen" $source.Name "" "Info"
            $age = Get-AuditRegistryValue -Path $source.Path -Name 'PasswordAgeDays'
            New-AuditCheck "Windows LAPS: Kennwortalter (Tage)" $(if ($null -eq $age) { "30 (Standard)" } else { $age }) "höchstens 30" $(if ($null -eq $age -or $age -le 30) { "OK" } else { "Prüfen" })
            $length = Get-AuditRegistryValue -Path $source.Path -Name 'PasswordLength'
            New-AuditCheck "Windows LAPS: Kennwortlänge" $(if ($null -eq $length) { "14 (Standard)" } else { $length }) "mindestens 14" $(if ($null -eq $length -or $length -ge 14) { "OK" } else { "Prüfen" })
            if ($directory -eq 2) {
                $encryption = Get-AuditRegistryValue -Path $source.Path -Name 'ADPasswordEncryptionEnabled'
                New-AuditCheck "Windows LAPS: Kennwort im AD verschlüsseln" $(if ($null -eq $encryption) { "1 (Standard)" } else { $encryption }) "1" $(if ($null -eq $encryption -or $encryption -eq 1) { "OK" } else { "Risiko" })
                if ($isDC) {
                    $dsrm = Get-AuditRegistryValue -Path $source.Path -Name 'ADBackupDSRMPassword'
                    New-AuditCheck "Windows LAPS: DSRM-Kennwort sichern" $dsrm "1" $(if ($dsrm -eq 1) { "OK" } else { "Prüfen" })
                }
            }
            New-AuditCheck "Windows LAPS: Verwaltetes Konto" $(if ($name = Get-AuditRegistryValue -Path $source.Path -Name 'AdministratorAccountName') { $name } else { "Integriertes Administratorkonto" }) "" "Info"
        } else {
            New-AuditCheck "Windows LAPS" "Nicht konfiguriert" "Konfiguriert" $(if ($legacyEnabled -and $legacyInstalled) { "Info" } elseif ($isDC) { "Prüfen" } else { "Risiko" })
        }
        New-AuditCheck "Microsoft LAPS (Vorgänger)" $(if ($legacyEnabled -and $legacyInstalled) { "Aktiv" } elseif ($legacyInstalled) { "Installiert, nicht aktiviert" } elseif ($legacyEnabled) { "Richtlinie gesetzt, Erweiterung fehlt" } else { "Nicht vorhanden" }) "Durch Windows LAPS ersetzen" $(if (($legacyInstalled -or $legacyEnabled) -and -not $active) { "Prüfen" } else { "OK" })
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-TimeSynchronization {
    try {
        $parameters = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
        $policy = 'HKLM:\SOFTWARE\Policies\Microsoft\W32Time\Parameters'
        $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
        $service = Get-Service -Name W32Time -ErrorAction SilentlyContinue
        $running = $null -ne $service -and [string]$service.Status -eq 'Running'
        New-AuditCheck "Windows-Zeitgeber (W32Time)" $(if ($null -eq $service) { "Nicht vorhanden" } else { [string]$service.Status }) "Running" $(if ($running) { "OK" } else { "Risiko" })

        $type = Get-AuditRegistryValue -Path $policy -Name 'Type'
        if ($null -eq $type) { $type = Get-AuditRegistryValue -Path $parameters -Name 'Type' }
        $server = Get-AuditRegistryValue -Path $policy -Name 'NtpServer'
        if ($null -eq $server) { $server = Get-AuditRegistryValue -Path $parameters -Name 'NtpServer' }
        $isPdc = $computer.DomainRole -eq 5
        # Domänenmitglieder folgen der Domänenhierarchie, nur der PDC-Emulator braucht eine externe Quelle
        $rating = if ($type -eq 'NoSync') { "Risiko" } elseif ($isPdc) { if ($type -in @('NTP', 'AllSync')) { "OK" } else { "Risiko" } } elseif ($computer.PartOfDomain) { if ($type -in @('NT5DS', 'AllSync')) { "OK" } else { "Prüfen" } } else { "OK" }
        New-AuditCheck "Synchronisierungsart" $type $(if ($isPdc) { "NTP (PDC-Emulator mit externer Quelle)" } elseif ($computer.PartOfDomain) { "NT5DS (Domänenhierarchie)" } else { "NTP" }) $rating
        New-AuditCheck "NTP-Server" $server "" "Info"
        if ($running) {
            $current = (& w32tm.exe /query /source 2>&1 | Out-String).Trim()
            $localClock = $current -match 'Local CMOS Clock|Free-running System Clock'
            New-AuditCheck "Aktuelle Zeitquelle" $current "Externe Quelle oder Domänencontroller" $(if ($localClock) { "Risiko" } else { "Info" })
        }
        $vmic = Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\TimeProviders\VMICTimeProvider' -Name 'Enabled'
        if ($computer.DomainRole -ge 4) {
            New-AuditCheck "Zeitabgleich mit Hyper-V-Host (VMICTimeProvider)" $vmic "0 auf Domänencontrollern" $(if ($vmic -eq 1) { "Prüfen" } else { "OK" })
        }
        New-AuditCheck "Zeitzone" ([System.TimeZoneInfo]::Local.DisplayName) "" "Info"
        New-AuditCheck "Systemzeit" (Get-Date -Format 'dd.MM.yyyy HH:mm:ss') "" "Info"
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-PendingReboot {
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $days = [int][math]::Floor(((Get-Date) - $os.LastBootUpTime).TotalDays)
        New-AuditCheck "Letzter Start" "$($os.LastBootUpTime.ToString('dd.MM.yyyy HH:mm')) (vor $days Tagen)" "Monatlicher Neustart nach Updates" $(if ($days -gt 45) { "Prüfen" } else { "OK" })
        $computerName = 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName'
        $checks = [ordered]@{
            "Komponentenspeicher (CBS)" = Test-Path -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
            "Windows Update" = Test-Path -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
            "Ausstehende Dateiumbenennungen" = @(Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name 'PendingFileRenameOperations' | Where-Object { $_ }).Count -gt 0
            "Computerumbenennung" = [string](Get-AuditRegistryValue -Path "$computerName\ActiveComputerName" -Name 'ComputerName') -ne [string](Get-AuditRegistryValue -Path "$computerName\ComputerName" -Name 'ComputerName')
            "Domänenbeitritt" = $null -ne (Get-AuditRegistryValue -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Netlogon' -Name 'JoinDomain')
        }
        foreach ($name in $checks.Keys) {
            New-AuditCheck "Neustart erforderlich: $name" $(if ($checks[$name]) { "Ja" } else { "Nein" }) "Nein" $(if ($checks[$name]) { "Prüfen" } else { "OK" })
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-MissingUpdates {
    try {
        $searcher = (New-Object -ComObject Microsoft.Update.Session -ErrorAction Stop).CreateUpdateSearcher()
        $result = $searcher.Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
        $rows = for ($i = 0; $i -lt $result.Updates.Count; $i++) {
            $update = $result.Updates.Item($i)
            [PSCustomObject]@{
                "Titel"           = $update.Title
                "KB"              = (@($update.KBArticleIDs | ForEach-Object { "KB$_" }) -join ", ")
                "Schweregrad"     = if ($update.MsrcSeverity) { $update.MsrcSeverity } else { "" }
                "Kategorie"       = (@($update.Categories | ForEach-Object { $_.Name }) -join ", ")
                "Veröffentlicht"  = $update.LastDeploymentChangeTime
                "Heruntergeladen" = if ($update.IsDownloaded) { "Ja" } else { "Nein" }
            }
        }
        if (@($rows).Count -eq 0) { return @([PSCustomObject]@{"Information" = "Keine fehlenden Updates gefunden"}) }
        return @($rows | Sort-Object "Veröffentlicht" -Descending)
    } catch {
        return @([PSCustomObject]@{"Fehler" = "Updatesuche fehlgeschlagen: " + $_.Exception.Message})
    }
}

function Get-WindowsUpdateSettings {
    try {
        $policy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        $useWsus = (Get-AuditRegistryValue -Path "$policy\AU" -Name 'UseWUServer') -eq 1
        $server = [string](Get-AuditRegistryValue -Path $policy -Name 'WUServer')
        New-AuditCheck "Updatequelle" $(if ($useWsus) { "WSUS: $server" } else { "Microsoft Update / Windows Update" }) "WSUS nur über HTTPS" $(if ($useWsus -and $server -like 'http://*') { "Risiko" } else { "OK" })
        if ($useWsus) { New-AuditCheck "WSUS-Zielgruppe" (Get-AuditRegistryValue -Path $policy -Name 'TargetGroup') "" "Info" }
        $noAuto = (Get-AuditRegistryValue -Path "$policy\AU" -Name 'NoAutoUpdate') -eq 1
        $option = Get-AuditRegistryValue -Path "$policy\AU" -Name 'AUOptions'
        $mode = if ($noAuto) { "Deaktiviert" } else {
            switch ([string]$option) {
                '2' { "Vor dem Herunterladen benachrichtigen" }
                '3' { "Herunterladen, vor der Installation benachrichtigen" }
                '4' { "Automatisch installieren" }
                '5' { "Lokaler Administrator entscheidet" }
                '7' { "Herunterladen, über Neustart benachrichtigen" }
                default { "Nicht konfiguriert (Windows-Standard)" }
            }
        }
        New-AuditCheck "Automatische Updates" $mode "Definierter Patch-Prozess" $(if ($noAuto) { "Prüfen" } else { "Info" })
        $service = Get-CimInstance -ClassName Win32_Service -Filter "Name='wuauserv'" -ErrorAction SilentlyContinue
        New-AuditCheck "Dienst Windows Update" $(if ($null -eq $service) { "Nicht vorhanden" } else { "$($service.State), Start: $($service.StartMode)" }) "Nicht deaktiviert" $(if ($null -eq $service -or $service.StartMode -eq 'Disabled') { "Risiko" } else { "OK" })
        try {
            $results = (New-Object -ComObject Microsoft.Update.AutoUpdate -ErrorAction Stop).Results
            foreach ($item in @(@{ Name = 'Letzte erfolgreiche Suche'; Date = $results.LastSearchSuccessDate; Days = 7 }, @{ Name = 'Letzte erfolgreiche Installation'; Date = $results.LastInstallationSuccessDate; Days = 45 })) {
                if ($null -eq $item.Date -or ([datetime]$item.Date).Year -lt 2000) {
                    New-AuditCheck $item.Name "Nie" "höchstens $($item.Days) Tage alt" "Prüfen"
                } else {
                    # Der Windows Update-Agent liefert UTC
                    $date = [datetime]::SpecifyKind([datetime]$item.Date, [DateTimeKind]::Utc).ToLocalTime()
                    New-AuditCheck $item.Name $date.ToString('dd.MM.yyyy HH:mm') "höchstens $($item.Days) Tage alt" $(if (((Get-Date) - $date).TotalDays -gt $item.Days) { "Prüfen" } else { "OK" })
                }
            }
        } catch {
            New-AuditCheck "Letzte Suche / Installation" "Nicht ermittelbar" "" "Info"
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = $_.Exception.Message})
    }
}

function Get-SystemBackupConfig {
    try {
        if ($null -eq (Get-Command Get-WBBackupSet -ErrorAction SilentlyContinue)) {
            return @([PSCustomObject]@{"Information" = "Windows Server-Sicherung nicht installiert (Feature Windows-Server-Backup)"})
        }
        $backups = @(Get-WBBackupSet -ErrorAction Stop | Sort-Object BackupTime -Descending | Select-Object -First 10)
        if ($backups.Count -eq 0) {
            return @([PSCustomObject]@{"Information" = "Keine Sicherungen vorhanden"})
        }
        return $backups | ForEach-Object {
            [PSCustomObject]@{
                "BackupTime" = $_.BackupTime
                "VersionId" = $_.VersionId
                "Target" = [string]$_.BackupTarget.Label
                "Volumes" = (@($_.Volume) | ForEach-Object { $_.MountPath }) -join ", "
                "RecoverableItems" = [string]$_.RecoverableItems
            }
        }
    } catch {
        return @([PSCustomObject]@{"Fehler" = "Windows Server-Sicherung: " + $_.Exception.Message})
    }
}

# PKI / Certificate Buttons
$window.FindName("ButtonInstalledCertificates").Add_Click({
    Start-AuditJob -FunctionName "Get-InstalledCertificates" -Status "Installierte Zertifikate werden geladen..."
})

$window.FindName("ButtonCertificateAuthorities").Add_Click({
    Start-AuditJob -FunctionName "Get-CertificateAuthorities" -Status "Zertifizierungsstellen werden geladen..."
})

$window.FindName("ButtonExpiringCertificates").Add_Click({
    Start-AuditJob -FunctionName "Get-ExpiringCertificates" -Status "Ablaufende Zertifikate werden geladen..."
})

# Erweiterte AD-Buttons
$window.FindName("ButtonADUsers").Add_Click({
    Start-AuditJob -FunctionName "Get-ADUserAccounts" -Status "AD Benutzerkonten werden geladen..."
})

$window.FindName("ButtonADFSMO").Add_Click({
    Start-AuditJob -FunctionName "Get-ADFSMORoles" -Status "AD FSMO-Rollen werden geladen..."
})

$window.FindName("ButtonADGroups").Add_Click({
    Start-AuditJob -FunctionName "Get-ADGroupAccounts" -Status "AD Gruppen werden geladen..."
})

$window.FindName("ButtonADServiceAccounts").Add_Click({
    Start-AuditJob -FunctionName "Get-ADServiceAccounts" -Status "AD Dienstkonten werden geladen..."
})

$window.FindName("ButtonADComputerSummary").Add_Click({
    Start-AuditJob -FunctionName "Get-ADComputerAccounts" -Status "AD Computerkonten-Übersicht wird geladen..."
})

$window.FindName("ButtonADPasswordPolicy").Add_Click({
    Start-AuditJob -FunctionName "Get-ADPasswordPolicy" -Status "AD Kennwortrichtlinien werden geladen..."
})

$window.FindName("ButtonADReplSites").Add_Click({
    Start-AuditJob -FunctionName "Get-ADReplicationSites" -Status "AD Replikationsstandorte werden geladen..."
})

$window.FindName("ButtonADReplSubnets").Add_Click({
    Start-AuditJob -FunctionName "Get-ADReplicationSubnets" -Status "AD Subnetze werden geladen..."
})

$window.FindName("ButtonADSiteLinks").Add_Click({
    Start-AuditJob -FunctionName "Get-ADReplicationSiteLinks" -Status "AD Standortverknüpfungen werden geladen..."
})

$window.FindName("ButtonADOptionalFeatures").Add_Click({
    Start-AuditJob -FunctionName "Get-ADOptionalFeatures" -Status "AD Optionale Features werden geladen..."
})

$window.FindName("ButtonADDCServiceHealth").Add_Click({
    Start-AuditJob -FunctionName "Get-ADDCServiceHealth" -Status "DC Dienststatus wird geladen..."
})

# Weitere Buttons (bislang ungenutzte Audit-Funktionen)
$window.FindName("ButtonFirewallProfiles").Add_Click({
    Start-AuditJob -FunctionName "Get-FirewallProfiles" -Status "Firewall Profile werden geladen..."
})

$window.FindName("ButtonServerBackup").Add_Click({
    Start-AuditJob -FunctionName "Get-SystemBackupConfig" -Status "Windows Server-Sicherungen werden geladen..."
})

$window.FindName("ButtonDefender").Add_Click({
    Start-AuditJob -FunctionName "Get-WindowsDefender" -Status "Microsoft Defender Status wird geladen..."
})

$window.FindName("ButtonUAC").Add_Click({
    Start-AuditJob -FunctionName "Get-UserAccountControl" -Status "UAC Einstellungen werden geladen..."
})

$window.FindName("ButtonADDcdiag").Add_Click({
    Start-AuditJob -FunctionName "Get-DomainControllerHealth" -Status "DC Diagnose (dcdiag) wird geladen..."
})

$window.FindName("ButtonDNSRecords").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSResourceRecords" -Status "DNS Ressourceneinträge werden geladen..."
})

$window.FindName("ButtonDNSStatistics").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSServerStatistics" -Status "DNS Statistiken werden geladen..."
})

$window.FindName("ButtonDNSScavenging").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSServerScavengingSettings" -Status "DNS Scavenging Einstellungen werden geladen..."
})

$window.FindName("ButtonDNSSec").Add_Click({
    Start-AuditJob -FunctionName "Get-DNSSecSettings" -Status "DNSSEC Zonen werden geladen..."
})

$window.FindName("ButtonDHCPAuthorized").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPServerAuthorization" -Status "Autorisierte DHCP Server werden geladen..."
})

$window.FindName("ButtonDHCPLeases").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPServerLeases" -Status "DHCP Leases werden geladen..."
})

$window.FindName("ButtonDHCPOptions").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPServerOptions" -Status "DHCP Serveroptionen werden geladen..."
})

$window.FindName("ButtonDHCPScopeStats").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPv4ScopeStatistics" -Status "DHCP Scope Statistiken werden geladen..."
})

$window.FindName("ButtonDHCPFailover").Add_Click({
    Start-AuditJob -FunctionName "Get-DHCPFailover" -Status "DHCP Failover wird geladen..."
})

$window.FindName("ButtonSQLServer").Add_Click({
    Start-AuditJob -FunctionName "Get-SQLServerInfo" -Status "SQL Server Dienste werden geladen..."
})

$window.FindName("ButtonExchange").Add_Click({
    Start-AuditJob -FunctionName "Get-ExchangeServerInfo" -Status "Exchange Server Dienste werden geladen..."
})

$window.FindName("ButtonSharePoint").Add_Click({
    Start-AuditJob -FunctionName "Get-SharePointInfo" -Status "SharePoint Dienste werden geladen..."
})

# Security Baseline, Zeit, Neustart und Updates
$window.FindName("ButtonLocalAdmins").Add_Click({
    Start-AuditJob -FunctionName "Get-LocalAdministrators" -Status "Lokale Administratoren werden geladen..."
})

$window.FindName("ButtonCredentialProtection").Add_Click({
    Start-AuditJob -FunctionName "Get-CredentialProtection" -Status "Schutz von Anmeldedaten wird geladen..."
})

$window.FindName("ButtonSmbSecurity").Add_Click({
    Start-AuditJob -FunctionName "Get-SmbSecurity" -Status "SMB-Einstellungen werden geladen..."
})

$window.FindName("ButtonTlsSettings").Add_Click({
    Start-AuditJob -FunctionName "Get-TlsSettings" -Status "TLS-Einstellungen werden geladen..."
})

$window.FindName("ButtonRemoteAccess").Add_Click({
    Start-AuditJob -FunctionName "Get-RemoteAccessSecurity" -Status "RDP- und WinRM-Einstellungen werden geladen..."
})

$window.FindName("ButtonServiceSecurity").Add_Click({
    Start-AuditJob -FunctionName "Get-ServiceSecurity" -Status "Dienstkonten und Pfade werden geladen..."
})

$window.FindName("ButtonAutostart").Add_Click({
    Start-AuditJob -FunctionName "Get-AutostartEntries" -Status "Autostart-Einträge werden geladen..."
})

$window.FindName("ButtonAuditPolicy").Add_Click({
    Start-AuditJob -FunctionName "Get-AuditPolicySettings" -Status "Überwachungsrichtlinie wird geladen..."
})

$window.FindName("ButtonPowerShellSecurity").Add_Click({
    Start-AuditJob -FunctionName "Get-PowerShellSecurity" -Status "PowerShell-Einstellungen werden geladen..."
})

$window.FindName("ButtonEventLogSettings").Add_Click({
    Start-AuditJob -FunctionName "Get-EventLogSettings" -Status "Ereignisprotokoll-Einstellungen werden geladen..."
})

$window.FindName("ButtonBitLocker").Add_Click({
    Start-AuditJob -FunctionName "Get-BitLockerStatus" -Status "BitLocker-Status wird geladen..."
})

$window.FindName("ButtonLapsStatus").Add_Click({
    Start-AuditJob -FunctionName "Get-LapsStatus" -Status "LAPS-Status wird geladen..."
})

$window.FindName("ButtonTimeSync").Add_Click({
    Start-AuditJob -FunctionName "Get-TimeSynchronization" -Status "Zeitsynchronisierung wird geladen..."
})

$window.FindName("ButtonPendingReboot").Add_Click({
    Start-AuditJob -FunctionName "Get-PendingReboot" -Status "Ausstehender Neustart wird geladen..."
})

$window.FindName("ButtonMissingUpdates").Add_Click({
    Start-AuditJob -FunctionName "Get-MissingUpdates" -Status "Fehlende Updates werden geladen..."
})

$window.FindName("ButtonUpdateSettings").Add_Click({
    Start-AuditJob -FunctionName "Get-WindowsUpdateSettings" -Status "Windows-Update-Einstellungen werden geladen..."
})

# Rollen und Server-Anwendungen
$window.FindName("ButtonDetectedRoles").Add_Click({
    Start-AuditJob -FunctionName "Get-InstalledServerRole" -Status "Installierte Rollen und Anwendungen werden erkannt..."
})

$window.FindName("ButtonDetectedApplications").Add_Click({
    Start-AuditJob -FunctionName "Get-ServerApplicationOverview" -Status "Server-Anwendungen werden geladen..."
})

$window.FindName("ButtonThirdPartyServices").Add_Click({
    Start-AuditJob -FunctionName "Get-ThirdPartyServices" -Status "Dienste anderer Hersteller werden geladen..."
})

$window.FindName("ButtonSQLConfig").Add_Click({
    Start-AuditJob -FunctionName "Get-SQLServerConfiguration" -Status "SQL Server Konfiguration wird geladen..."
})

foreach ($name in $script:ApplicationButtons.Keys) {
    $window.FindName($name).Add_Click({
        param($s, $e)
        $application = $script:ApplicationButtons[$s.Name]
        Start-AuditJob -FunctionName "Get-ServerApplicationReport" -Status "$($application.Name) wird geladen..." -Parameters @{ Id = $application.Id }
    })
}

# Beim Start Rollen und Anwendungen erkennen; danach zeigt die Seitenleiste nur vorhandene
$window.Add_ContentRendered({
    $window.FindName("ButtonDetectedRoles").RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
})

# Beim Schließen laufenden Hintergrund-Audit abbrechen
$window.Add_Closing({
    $script:AuditTimer.Stop()
    $script:FullReport = $null
    if ($null -ne $script:AuditJob) {
        try { [void]$script:AuditJob.PowerShell.BeginStop($null, $null) } catch { Write-Verbose $_.Exception.Message }
    }
})

# ============================================================================
# MAIN
# ============================================================================

[void]$window.ShowDialog()
# Nur abgeschlossene Aufträge freigeben – ein noch laufender (gestoppter) Runspace endet mit dem Prozess
if ($null -ne $script:AuditJob -and $script:AuditJob.Handle.IsCompleted) { Remove-AuditJob }
