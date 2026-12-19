param([switch]$Silent)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$ConfigFile = Join-Path $PSScriptRoot "config.json"

# 1. Загрузка или создание config.json
$DefaultConfig = [ordered]@{
    AccountName           = "Auto_VPNGate"
    SoftEtherDir          = "C:\Program Files\SoftEther VPN Client"
    NicName               = "VPN"
    EnableWatchdog        = $true
    WatchdogInterval      = 15
    SpeedCheckIntervalMin = 10
    MinSpeedMbps          = 0.5
    ScanTimeoutMs         = 450
    EnableSoundAlerts     = $true
    EnableTlsFilter       = $false
    EnableDpiMasking      = $true
    RaceConcurrency       = 3
    RandomizeMac          = $true
    CustomDns             = @("1.1.1.1", "9.9.9.9")
    FavoriteCountries     = @("Japan", "Netherlands", "Germany", "Korea Republic of")
    EnableKillSwitch      = $false
    EnableSplitTunneling  = $false
    MinimizeToTray        = $true
}

if (-not (Test-Path $ConfigFile)) {
    [System.IO.File]::WriteAllText($ConfigFile, ($DefaultConfig | ConvertTo-Json -Depth 3), $Utf8NoBom)
    Write-Host "Создан обновленный файл настроек config.json" -ForegroundColor DarkCyan
}

$Cfg = Get-Content $ConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
$AccountName           = $Cfg.AccountName
$SoftEtherDir          = $Cfg.SoftEtherDir
$NicName               = $Cfg.NicName
$EnableWatchdog        = [bool]$Cfg.EnableWatchdog
$WatchdogInterval      = [int]$Cfg.WatchdogInterval
$SpeedCheckIntervalMin = if ($null -ne $Cfg.SpeedCheckIntervalMin -and [int]$Cfg.SpeedCheckIntervalMin -ge 1) { [int]$Cfg.SpeedCheckIntervalMin } else { 10 }
$MinSpeedMbps          = [double]$Cfg.MinSpeedMbps
$ScanTimeoutMs         = if ($null -ne $Cfg.ScanTimeoutMs -and [int]$Cfg.ScanTimeoutMs -ge 100) { [int]$Cfg.ScanTimeoutMs } else { 450 }
$EnableSoundAlerts     = [bool]$Cfg.EnableSoundAlerts
$EnableTlsFilter       = if ($null -ne $Cfg.EnableTlsFilter) { [bool]$Cfg.EnableTlsFilter } else { $false }
$EnableDpiMasking      = if ($null -ne $Cfg.EnableDpiMasking) { [bool]$Cfg.EnableDpiMasking } else { $true }
$RaceConcurrency       = if ($null -ne $Cfg.RaceConcurrency -and [int]$Cfg.RaceConcurrency -ge 1) { [int]$Cfg.RaceConcurrency } else { 3 }
$RandomizeMac          = if ($null -ne $Cfg.RandomizeMac) { [bool]$Cfg.RandomizeMac } else { $true }
$CustomDns             = if ($null -ne $Cfg.CustomDns) { @($Cfg.CustomDns) } else { @("1.1.1.1", "9.9.9.9") }
$FavoriteCountries     = if ($null -ne $Cfg.FavoriteCountries) { @($Cfg.FavoriteCountries) } else { @("Japan", "Netherlands", "Germany") }
$EnableKillSwitch      = if ($null -ne $Cfg.EnableKillSwitch) { [bool]$Cfg.EnableKillSwitch } else { $false }
$EnableSplitTunneling  = if ($null -ne $Cfg.EnableSplitTunneling) { [bool]$Cfg.EnableSplitTunneling } else { $false }
$MinimizeToTray        = if ($null -ne $Cfg.MinimizeToTray) { [bool]$Cfg.MinimizeToTray } else { $true }

$VpnCmdPath        = Join-Path $SoftEtherDir "vpncmd.exe"
$CsPath            = Join-Path $PSScriptRoot "MemReader.cs"
$ConfigCountryFile = Join-Path $PSScriptRoot "last_country.txt"
$BadIpsFile        = Join-Path $PSScriptRoot "bad_ips.txt"
$GoodServersFile   = Join-Path $PSScriptRoot "good_servers.txt"
$PortStatsFile     = Join-Path $PSScriptRoot "port_stats.json"
$ServerScoresFile  = Join-Path $PSScriptRoot "server_scores.json"
$SnapshotFile      = Join-Path $PSScriptRoot "servers_snapshot.json"
$BypassRoutesFile  = Join-Path $PSScriptRoot "bypass_routes.txt"

if (-not (Test-Path $CsPath) -or -not (Test-Path $VpnCmdPath)) {
    Write-Host "Ошибка: проверьте наличие MemReader.cs и vpncmd.exe" -ForegroundColor Red
    Start-Sleep -Seconds 5; exit
}

Add-Type -Path $CsPath -ReferencedAssemblies System.Drawing

$script:ConsoleVisible = -not $Silent
if ($Silent) { [MemReader]::SetConsoleVisibility($false) }

# 2. Автозапуск SoftEther VPN Client Manager
$Proc = Get-Process -Name "vpncmgr*" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $Proc) {
    $GuiExe = Get-ChildItem -Path $SoftEtherDir -Filter "vpncmgr*.exe" | Sort-Object Name -Descending | Select-Object -First 1
    if ($GuiExe) {
        Write-Host "Запускаем SoftEther VPN Client Manager..." -ForegroundColor Cyan
        Start-Process $GuiExe.FullName
        Start-Sleep -Seconds 3
        $Proc = Get-Process -Name "vpncmgr*" -ErrorAction SilentlyContinue | Select-Object -First 1
    }
}
if (-not $Proc) { Write-Host "Не удалось запустить SoftEther." -ForegroundColor Red; Start-Sleep -Seconds 5; exit }

$Countries = @(
    "Japan", "Korea Republic of", "United States", "Netherlands", "Germany",
    "United Kingdom", "Finland", "France", "Canada", "Singapore", "Taiwan",
    "Hong Kong", "Thailand", "Viet Nam", "India", "Brazil", "Australia",
    "Poland", "Sweden", "Switzerland", "Romania", "Spain", "Italy", "Turkey"
)

function Get-FreshServers {
    $Raw = [MemReader]::ExtractServerEntries($Proc.Id, $Countries)
    $List = foreach ($Item in $Raw) {
        $P = $Item -split "\|"
        if ($P[0] -notmatch "^(0\.|1\.|2\.|3\.|4\.|5\.|10\.|127\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|255\.|224\.|8\.8\.|1\.1\.)") {
            [PSCustomObject]@{ IP = $P[0]; Country = $P[1] }
        }
    }
    $Unique = @($List | Sort-Object { $_.Country -eq "Other" } | Group-Object IP | ForEach-Object { $_.Group[0] })

    if ($Unique.Count -gt 5) {
        [System.IO.File]::WriteAllText($SnapshotFile, ($Unique | ConvertTo-Json -Depth 2), $Utf8NoBom)
        return $Unique
    }

    if ((Test-Path $SnapshotFile) -and ((Get-Item $SnapshotFile).LastWriteTime -gt (Get-Date).AddHours(-3))) {
        try {
            $Snap = Get-Content $SnapshotFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Snap -and $Snap.Count -gt 5) { return ,$Snap }
        } catch { }
    }
    return $Unique
}

function Select-TargetCountry($ForcePrompt) {
    if ($ForcePrompt) {
        [MemReader]::SetConsoleVisibility($true)
        $script:ConsoleVisible = $true
    }
    while ($true) {
        $script:Servers = Get-FreshServers
        if ($script:Servers.Count -gt 5) { break }
        if (-not $script:ConsoleVisible) {
            [MemReader]::SetConsoleVisibility($true)
            $script:ConsoleVisible = $true
        }
        Write-Host "Откройте окно 'VPN Gate Public VPN Relay Servers' в SoftEther..." -ForegroundColor Yellow
        Start-Sleep -Seconds 3
    }

    $Groups = @($script:Servers | Where-Object { $_.Country -ne "Other" } | Group-Object Country | Sort-Object Count -Descending)
    $LastCountry = "All"
    if (Test-Path $ConfigCountryFile) {
        $RawSaved = [System.IO.File]::ReadAllText($ConfigCountryFile, $Utf8NoBom)
        if ($RawSaved) {
            $Cleaned = ($RawSaved -replace "\uFEFF", "").Trim()
            if ($Cleaned -ne "") { $LastCountry = $Cleaned }
        }
    }

    if ($Silent -and (-not $ForcePrompt)) {
        $script:SelName = $LastCountry
        return
    }

    Write-Host "`n=== ДОСТУПНЫЕ СТРАНЫ (кроме РФ) ===" -ForegroundColor Cyan
    Write-Host "  [0] Все зарубежные страны ($($script:Servers.Count))"
    Write-Host "  [F] Избранные страны ($($FavoriteCountries -join ', '))" -ForegroundColor Magenta
    $Map = @{}; $Idx = 1
    foreach ($G in $Groups) {
        Write-Host "  [$Idx] $($G.Name) — $($G.Count)"
        $Map[$Idx] = $G.Name; $Idx++
    }

    $ChangeRequested = $ForcePrompt
    if (-not $ForcePrompt) {
        try {
            while ([Console]::KeyAvailable) { [Console]::ReadKey($true) | Out-Null }
            Write-Host "`nПрошлый выбор: [$LastCountry]. Нажмите любую клавишу за 4 сек, чтобы сменить..." -ForegroundColor Gray
            $Deadline = (Get-Date).AddSeconds(4)
            while ((Get-Date) -lt $Deadline) {
                if ([Console]::KeyAvailable) { [Console]::ReadKey($true) | Out-Null; $ChangeRequested = $true; break }
                Start-Sleep -Milliseconds 100
            }
        } catch { }
    }

    $script:SelName = $LastCountry
    if ($ChangeRequested) {
        $Choice = (Read-Host "Введите номер страны (0 — все, F — избранные)").Trim()
        if ($Choice -eq "F" -or $Choice -eq "f") {
            $script:SelName = "Favorites"
        } elseif ($Choice -match "^\d+$" -and [int]$Choice -gt 0 -and $Map.ContainsKey([int]$Choice)) {
            $script:SelName = $Map[[int]$Choice]
        } else {
            $script:SelName = "All"
        }
        [System.IO.File]::WriteAllText($ConfigCountryFile, $script:SelName, $Utf8NoBom)
    }
    Write-Host "Активный фильтр: $($script:SelName)" -ForegroundColor Green
}

Select-TargetCountry $false
# 3. Системный трей (цветная индикация), автозапуск Windows, Split Tunneling и Kill Switch
$script:IconYellow = [MemReader]::CreateStatusIcon([System.Drawing.Color]::Gold)
$script:IconGreen  = [MemReader]::CreateStatusIcon([System.Drawing.Color]::LimeGreen)
$script:IconRed    = [MemReader]::CreateStatusIcon([System.Drawing.Color]::Crimson)

$script:TrayIcon = New-Object System.Windows.Forms.NotifyIcon
$script:TrayIcon.Icon = $script:IconYellow
$script:TrayIcon.Text = "VPN Gate AutoConnect — Поиск..."
$script:TrayIcon.Visible = $true

function Set-TrayStatus([string]$State, [string]$Tooltip) {
    try {
        if ($State -eq "OK") { $script:TrayIcon.Icon = $script:IconGreen }
        elseif ($State -eq "ERR") { $script:TrayIcon.Icon = $script:IconRed }
        else { $script:TrayIcon.Icon = $script:IconYellow }
        if ($Tooltip.Length -gt 63) { $Tooltip = $Tooltip.Substring(0, 60) + "..." }
        $script:TrayIcon.Text = $Tooltip
    } catch { }
}

$TrayMenu    = New-Object System.Windows.Forms.ContextMenu
$MenuShow    = $TrayMenu.MenuItems.Add("Показать / скрыть окно лога")
$MenuStats   = $TrayMenu.MenuItems.Add("Статистика сессии [S]")
$MenuNext    = $TrayMenu.MenuItems.Add("Следующий сервер [N]")
$MenuDeep    = $TrayMenu.MenuItems.Add("Глубокий поиск по 60 портам [P]")
$MenuCountry = $TrayMenu.MenuItems.Add("Сменить страну [C]")
$TrayMenu.MenuItems.Add("-") | Out-Null
$MenuAuto    = $TrayMenu.MenuItems.Add("Автозапуск с Windows [A] (вкл/выкл)")
$TrayMenu.MenuItems.Add("-") | Out-Null
$MenuExit    = $TrayMenu.MenuItems.Add("Выход (отключить Kill Switch)")
$script:TrayIcon.ContextMenu = $TrayMenu

$script:TrayAction = ""

$MenuShow.Add_Click({
    $script:ConsoleVisible = -not $script:ConsoleVisible
    [MemReader]::SetConsoleVisibility($script:ConsoleVisible)
})
$script:TrayIcon.Add_DoubleClick({
    $script:ConsoleVisible = -not $script:ConsoleVisible
    [MemReader]::SetConsoleVisibility($script:ConsoleVisible)
})
$MenuStats.Add_Click({ Show-SessionStats })
$MenuNext.Add_Click({ $script:TrayAction = "N"; $script:AbortToMenu = $true })
$MenuDeep.Add_Click({ $script:TrayAction = "P"; $script:AbortToMenu = $true })
$MenuCountry.Add_Click({ $script:TrayAction = "C"; $script:AbortToMenu = $true })
$MenuAuto.Add_Click({ Toggle-WindowsAutostart })
$MenuExit.Add_Click({ $script:TrayAction = "EXIT"; $script:AbortToMenu = $true })

function Show-TrayBalloon($Title, $Text, $IsError) {
    try {
        $script:TrayIcon.BalloonTipTitle = $Title
        $script:TrayIcon.BalloonTipText = $Text
        $script:TrayIcon.BalloonTipIcon = if ($IsError) { [System.Windows.Forms.ToolTipIcon]::Error } else { [System.Windows.Forms.ToolTipIcon]::Info }
        $script:TrayIcon.ShowBalloonTip(4000)
    } catch { }
}

function Toggle-WindowsAutostart {
    $TaskName = "SoftEther_VPNGate_AutoConnect"
    $Check = schtasks /Query /TN $TaskName 2>$null
    if ($LASTEXITCODE -eq 0) {
        schtasks /Delete /TN $TaskName /F | Out-Null
        Show-TrayBalloon "Автозапуск отключен" "Задача удалена из Планировщика Windows." $false
        Write-Host "`n[Автозапуск] Задача удалена из Планировщика Windows." -ForegroundColor Yellow
    } else {
        $ScriptPath = Join-Path $PSScriptRoot "AutoConnect.ps1"
        $Cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" -Silent"
        schtasks /Create /TN $TaskName /TR $Cmd /SC ONLOGON /RL HIGHEST /F | Out-Null
        Show-TrayBalloon "Автозапуск включен" "VPN будет запускаться тихо при входе в Windows без UAC." $false
        Write-Host "`n[Автозапуск] Успешно добавлено в Планировщик Windows (тихий запуск без UAC)." -ForegroundColor Green
    }
}

function Apply-SplitTunneling {
    if (-not $EnableSplitTunneling) { return }
    try {
        $PhysRoute = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue |
            Where-Object { $_.InterfaceAlias -notmatch [regex]::Escape($NicName) -and $_.NextHop -ne "0.0.0.0" } |
            Sort-Object RouteMetric | Select-Object -First 1

        if (-not $PhysRoute) { return }
        $Gw = $PhysRoute.NextHop
        $IfIdx = $PhysRoute.InterfaceIndex

        $Subnets = @(
            "5.255.192.0/18", "77.88.0.0/18", "87.250.224.0/19", "93.158.128.0/18", "213.180.192.0/19",
            "87.240.128.0/18", "95.213.0.0/18", "185.32.187.0/24", "195.208.0.0/16", "212.193.0.0/16",
            "109.207.0.0/18", "185.157.96.0/22", "178.248.232.0/21", "185.5.136.0/22", "91.213.144.0/22"
        )
        if (Test-Path $BypassRoutesFile) {
            $CustomNets = @([System.IO.File]::ReadAllLines($BypassRoutesFile, $Utf8NoBom) | Where-Object { $_.Trim() -match "^\d+\.\d+\.\d+\.\d+/\d+$" })
            $Subnets += $CustomNets
        }

        foreach ($Net in ($Subnets | Select-Object -Unique)) {
            route delete $Net 2>$null | Out-Null
            route add $Net $Gw metric 5 if $IfIdx 2>$null | Out-Null
        }
		$script:AppliedRoutes = $UniqueNets
        Write-Host "  -> [Split Tunneling] Маршруты исключений РФ обновлены (шлюз $Gw)." -ForegroundColor DarkCyan
    } catch { }
}

function Set-KillSwitch([bool]$Block) {
    if (-not $EnableKillSwitch) { return }
    $RuleName = "VPNGate_AutoConnect_KillSwitch"
    try {
        netsh advfirewall firewall delete rule name="$RuleName" | Out-Null
        if ($Block) {
            $GuiExe = Join-Path $SoftEtherDir "vpncmgr_x64.exe"
            if (-not (Test-Path $GuiExe)) { $GuiExe = Join-Path $SoftEtherDir "vpncmgr.exe" }
            $SvcExe = Join-Path $SoftEtherDir "vpnclient_x64.exe"
            if (-not (Test-Path $SvcExe)) { $SvcExe = Join-Path $SoftEtherDir "vpnclient.exe" }

            netsh advfirewall firewall add rule name="$RuleName" dir=out action=block profile=any enable=yes | Out-Null
            netsh advfirewall firewall add rule name="${RuleName}_AllowSvc" dir=out action=allow program="$SvcExe" enable=yes | Out-Null
            netsh advfirewall firewall add rule name="${RuleName}_AllowGui" dir=out action=allow program="$GuiExe" enable=yes | Out-Null
            Write-Host "  [Kill Switch] Исходящий трафик мимо VPN заблокирован." -ForegroundColor Red
        } else {
            netsh advfirewall firewall delete rule name="${RuleName}_AllowSvc" | Out-Null
            netsh advfirewall firewall delete rule name="${RuleName}_AllowGui" | Out-Null
        }
    } catch { }
}

function Apply-DpiMasking([string]$Acc) {
    if (-not $EnableDpiMasking) { return }
    try {
        & $VpnCmdPath /CLIENT localhost /CMD AccountHttpHeaderAdd $Acc /NAME:"User-Agent" /DATA:"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36" | Out-Null
        & $VpnCmdPath /CLIENT localhost /CMD AccountHttpHeaderAdd $Acc /NAME:"Accept-Language" /DATA:"en-US,en;q=0.9" | Out-Null
    } catch { }
}

function Play-Alert($Type) {
    if (-not $EnableSoundAlerts) { return }
    if ($Type -eq "OK") { [System.Media.SystemSounds]::Asterisk.Play() }
    else { [System.Media.SystemSounds]::Hand.Play() }
}

function Test-AbortToMenu {
    [System.Windows.Forms.Application]::DoEvents()
    if ($script:TrayAction -ne "") {
        $script:AbortToMenu = $true
        return $true
    }
    try {
        while ([Console]::KeyAvailable) {
            $Key = [Console]::ReadKey($true).Key
            if ($Key -eq "C" -or $Key -eq "M") {
                $script:AbortToMenu = $true
                return $true
            }
        }
    } catch { }
    return $false
}

function Set-RandomAdapterMac {
    if (-not $RandomizeMac) { return }
    try {
        $Bytes = New-Object byte[] 6
        (New-Object System.Random).NextBytes($Bytes)
        $Bytes[0] = ($Bytes[0] -band 0xFE) -bor 0x02
        $Mac = ($Bytes | ForEach-Object { $_.ToString("X2") }) -join ""
        & $VpnCmdPath /CLIENT localhost /CMD NicSetSetting $NicName /MAC:$Mac | Out-Null
    } catch { }
}

function Apply-CustomDns {
    if (-not $CustomDns -or $CustomDns.Count -eq 0) { return }
    try {
        $Adapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -match "VPN Client Adapter" -and $_.Name -match [regex]::Escape($NicName) } | Select-Object -First 1
        if ($Adapter) {
            Set-DnsClientServerAddress -InterfaceIndex $Adapter.ifIndex -ServerAddresses $CustomDns -ErrorAction SilentlyContinue
        }
    } catch { }
}
function Get-FormattedBytes([long]$Bytes) {
    if ($Bytes -ge 1GB) { return "{0:N2} ГБ" -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return "{0:N2} МБ" -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return "{0:N1} КБ" -f ($Bytes / 1KB) }
    return "$Bytes Б"
}

function Show-SessionStats {
    $Uptime = (Get-Date) - $script:ConnectedAt
    $UptimeStr = "{0:D2}ч {1:D2}м {2:D2}с" -f [int]$Uptime.TotalHours, $Uptime.Minutes, $Uptime.Seconds

    $RxBytes = 0L; $TxBytes = 0L
    try {
        $Adapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -match "VPN Client Adapter" -and $_.Name -match [regex]::Escape($NicName) } | Select-Object -First 1
        if ($Adapter) {
            $NetStat = Get-NetAdapterStatistics -Name $Adapter.Name -ErrorAction SilentlyContinue
            if ($NetStat) {
                $RxBytes = [long]$NetStat.ReceivedBytes - $script:BaseRxBytes
                $TxBytes = [long]$NetStat.SentBytes - $script:BaseTxBytes
                if ($RxBytes -lt 0) { $RxBytes = [long]$NetStat.ReceivedBytes }
                if ($TxBytes -lt 0) { $TxBytes = [long]$NetStat.SentBytes }
            }
        }
    } catch { }

    $RxStr = Get-FormattedBytes $RxBytes
    $TxStr = Get-FormattedBytes $TxBytes
    $Msg = "Сервер: $($script:CurrentEndpoint) ($($script:SelName))`nАптайм: $UptimeStr | Скачано: $RxStr | Отдано: $TxStr"
    Write-Host "`n[Статистика сессии]`n$Msg" -ForegroundColor Cyan
    Show-TrayBalloon "Статистика VPN сессии" $Msg $false
}

function Test-BackgroundSpeed {
    try {
        $SpeedUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9zcGVlZC5jbG91ZGZsYXJlLmNvbS9fX2Rvd24/Ynl0ZXM9MjUwMDAw"))
        $Sw = [System.Diagnostics.Stopwatch]::StartNew()
        $Data = Invoke-WebRequest -Uri $SpeedUrl -UseBasicParsing -TimeoutSec 7
        $Sw.Stop()
        $Bytes = if ($Data.RawContentLength -gt 0) { $Data.RawContentLength } else { 250000 }
        return [Math]::Round((($Bytes * 8) / 1000000) / $Sw.Elapsed.TotalSeconds, 2)
    } catch {
        return 0.0
    }
}

function Record-PortSuccess($Port) {
    $PortStr = [string]$Port
    $Stats = @{}
    if (Test-Path $PortStatsFile) {
        try {
            $Loaded = Get-Content $PortStatsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($Prop in $Loaded.PSObject.Properties) { $Stats[$Prop.Name] = [int]$Prop.Value }
        } catch { }
    }
    if ($Stats.ContainsKey($PortStr)) { $Stats[$PortStr]++ } else { $Stats[$PortStr] = 1 }
    [System.IO.File]::WriteAllText($PortStatsFile, ($Stats | ConvertTo-Json -Depth 2), $Utf8NoBom)
}

function Get-PrioritizedPorts([int[]]$BasePorts) {
    if (-not (Test-Path $PortStatsFile)) { return $BasePorts }
    try {
        $Loaded = Get-Content $PortStatsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $Ranked = @()
        foreach ($Prop in $Loaded.PSObject.Properties) {
            $PNum = [int]$Prop.Name
            if ($BasePorts -contains $PNum) { $Ranked += [PSCustomObject]@{ Port = $PNum; Hits = [int]$Prop.Value } }
        }
        $TopPorts = @($Ranked | Sort-Object Hits -Descending | ForEach-Object { $_.Port })
        $RestPorts = @($BasePorts | Where-Object { $TopPorts -notcontains $_ })
        return [int[]]($TopPorts + $RestPorts)
    } catch { return $BasePorts }
}

function Update-ServerScore($Endpoint, $Delta) {
    $CleanEp = $Endpoint.Trim()
    $Scores = @{}
    if (Test-Path $ServerScoresFile) {
        try {
            $Loaded = Get-Content $ServerScoresFile -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($Prop in $Loaded.PSObject.Properties) { $Scores[$Prop.Name] = [double]$Prop.Value }
        } catch { }
    }
    $Cur = if ($Scores.ContainsKey($CleanEp)) { $Scores[$CleanEp] } else { 10.0 }
    $NewVal = [Math]::Max(0, [Math]::Round($Cur + $Delta, 1))
    if ($NewVal -le 0) { $Scores.Remove($CleanEp) } else { $Scores[$CleanEp] = $NewVal }
    [System.IO.File]::WriteAllText($ServerScoresFile, ($Scores | ConvertTo-Json -Depth 2), $Utf8NoBom)
}

function Get-ServerScore($Endpoint) {
    if (-not (Test-Path $ServerScoresFile)) { return 10.0 }
    try {
        $Loaded = Get-Content $ServerScoresFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $Prop = $Loaded.PSObject.Properties[$Endpoint.Trim()]
        if ($Prop) { return [double]$Prop.Value }
    } catch { }
    return 10.0
}

function Save-GoodServer($Endpoint, $Country, $InitialBonus) {
    $CleanEp = $Endpoint.Trim()
    $CleanCountry = ($Country -replace "\s*\(.*\)$", "").Trim()
    if ($CleanCountry -eq "") { $CleanCountry = "Unknown" }

    Update-ServerScore $CleanEp $InitialBonus
    $Entry = "$CleanEp|$CleanCountry"
    $Existing = if (Test-Path $GoodServersFile) { @([System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom)) } else { @() }
    $Map = @{}
    $Map[$CleanEp] = $Entry
    foreach ($L in $Existing) {
        $T = $L.Trim()
        if ($T -ne "") {
            $EpKey = ($T -split "\|")[0].Trim()
            if (-not $Map.ContainsKey($EpKey)) { $Map[$EpKey] = $T }
        }
    }
    $Sorted = @($Map.Values | Sort-Object { Get-ServerScore (($_ -split "\|")[0]) } -Descending | Select-Object -First 30)
    [System.IO.File]::WriteAllLines($GoodServersFile, [string[]]$Sorted, $Utf8NoBom)
}

function Remove-GoodServer($EndpointOrIp) {
    $TargetIp = (($EndpointOrIp.Trim()) -split ":")[0]
    if (Test-Path $GoodServersFile) {
        $Lines = [System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom)
        $Filtered = New-Object System.Collections.Generic.List[string]
        foreach ($L in $Lines) {
            $CleanLine = $L.Trim()
            if ($CleanLine -ne "" -and (-not $CleanLine.StartsWith("${TargetIp}:"))) { $Filtered.Add($CleanLine) }
        }
        [System.IO.File]::WriteAllLines($GoodServersFile, $Filtered.ToArray(), $Utf8NoBom)
    }
}

function Add-BadIp($Ip) {
    $CleanIp = $Ip.Trim()
    $Existing = if (Test-Path $BadIpsFile) { @([System.IO.File]::ReadAllLines($BadIpsFile, $Utf8NoBom)) } else { @() }
    if ($Existing -notcontains $CleanIp) {
        $Updated = @($Existing + $CleanIp | Where-Object { $_.Trim() -ne "" })
        [System.IO.File]::WriteAllLines($BadIpsFile, [string[]]$Updated, $Utf8NoBom)
    }
}
function Test-VpnQuality {
    if (Test-AbortToMenu) { return $false }
    Apply-CustomDns
    Apply-SplitTunneling
    Write-Host "  -> Проверяем внешний IP и скорость канала..." -ForegroundColor Cyan
    Start-Sleep -Milliseconds 700
    if (Test-AbortToMenu) { return $false }
    try {
        $GeoUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9pcHdoby5pcy8="))
        $SpeedUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9zcGVlZC5jbG91ZGZsYXJlLmNvbS9fX2Rvd24/Ynl0ZXM9NTAwMDAw"))

        $Info = Invoke-RestMethod -Uri $GeoUrl -TimeoutSec 6
        $ExtIp = $Info.ip
        $ExtLoc = "$($Info.country), $($Info.city)"

        $Sw = [System.Diagnostics.Stopwatch]::StartNew()
        $Data = Invoke-WebRequest -Uri $SpeedUrl -UseBasicParsing -TimeoutSec 8
        $Sw.Stop()

        $Bytes = $Data.RawContentLength
        if ($Bytes -le 0) { $Bytes = 500000 }
        $Mbps = [Math]::Round((($Bytes * 8) / 1000000) / $Sw.Elapsed.TotalSeconds, 2)

        Write-Host "  -> Внешний IP: $ExtIp ($ExtLoc) | Скорость: $Mbps Мбит/с" -ForegroundColor Green
        if ($Mbps -lt $MinSpeedMbps) {
            Write-Host "  -> Скорость ниже порога ($MinSpeedMbps Мбит/с), ищем быстрее..." -ForegroundColor Yellow
            return $false
        }
        $script:LastSpeedMbps = $Mbps
        $script:LastConnSummary = "$ExtLoc | $ExtIp | $Mbps Мбит/с"
        return $true
    } catch {
        Write-Host "  -> Туннель не пропускает трафик, пропускаем сервер..." -ForegroundColor Yellow
        return $false
    }
}

function Cleanup-RaceAccounts([int]$Count, [string]$KeepAcc) {
    for ($i = 1; $i -le $Count; $i++) {
        $Acc = "${AccountName}_${i}"
        if ($Acc -ne $KeepAcc) {
            & $VpnCmdPath /CLIENT localhost /CMD AccountDisconnect $Acc | Out-Null
            & $VpnCmdPath /CLIENT localhost /CMD AccountDelete $Acc | Out-Null
        }
    }
}

function Try-EndpointRace($Candidates) {
    if (Test-AbortToMenu) { return $false }
    $Batch = @($Candidates)
    $Count = $Batch.Count
    if ($Count -eq 0) { return $false }

    Set-RandomAdapterMac
    & $VpnCmdPath /CLIENT localhost /CMD AccountDisconnect $AccountName | Out-Null
    & $VpnCmdPath /CLIENT localhost /CMD AccountDelete $AccountName | Out-Null
    Cleanup-RaceAccounts 5 ""

    for ($i = 0; $i -lt $Count; $i++) {
        $Acc = "${AccountName}_$($i + 1)"
        $Ep = $Batch[$i].Endpoint
        $CName = $Batch[$i].Country
        Write-Host "  -> [Гонка $($i + 1)/$Count] Пробуем $Ep [$CName]... ([C] — меню)" -ForegroundColor White
        & $VpnCmdPath /CLIENT localhost /CMD AccountCreate $Acc /SERVER:$Ep /HUB:VPNGATE /USERNAME:vpn /NICNAME:$NicName | Out-Null
        & $VpnCmdPath /CLIENT localhost /CMD AccountPasswordSet $Acc /PASSWORD:vpn /TYPE:standard | Out-Null
        Apply-DpiMasking $Acc
        & $VpnCmdPath /CLIENT localhost /CMD AccountConnect $Acc | Out-Null
    }

    $WinnerIdx = -1
    for ($step = 1; $step -le 14; $step++) {
        if (Test-AbortToMenu) { break }
        Start-Sleep -Milliseconds 300
        for ($i = 0; $i -lt $Count; $i++) {
            $Acc = "${AccountName}_$($i + 1)"
            $St = (& $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $Acc) -join "`n"
            if ($St -match "Connection Completed|Подключено|Сеанс установлен") {
                $WinnerIdx = $i; break
            }
        }
        if ($WinnerIdx -ge 0) { break }
    }

    if ($WinnerIdx -ge 0) {
        $WinAcc = "${AccountName}_$($WinnerIdx + 1)"
        $WinEp = $Batch[$WinnerIdx].Endpoint
        $WinCountry = $Batch[$WinnerIdx].Country
        Cleanup-RaceAccounts $Count $WinAcc

                if (Test-VpnQuality) {
            $script:ActiveAccount = $WinAcc
            Apply-CustomDns
            Apply-SplitTunneling

            Write-Host "[OK] ПОДКЛЮЧЕНО к $WinEp [$WinCountry] (профиль $WinAcc)!" -ForegroundColor Green
            Save-GoodServer $WinEp $WinCountry ([Math]::Min(15, $script:LastSpeedMbps))
            Record-PortSuccess (($WinEp -split ":")[1])
            $script:CurrentEndpoint = $WinEp
            $script:ConnectedAt = Get-Date
            return $true
        }
    }

    Cleanup-RaceAccounts $Count ""
    return $false
}
function Connect-BestVpn {
    $script:AbortToMenu = $false
    Set-TrayStatus "SCAN" "VPN Gate AutoConnect — Поиск сервера..."
    & $VpnCmdPath /CLIENT localhost /CMD NicCreate $NicName | Out-Null
    $FreshList = Get-FreshServers
    if ($FreshList.Count -gt 5) { $script:Servers = $FreshList }

    if ($script:SelName -eq "All") {
        $Target = @($script:Servers)
    } elseif ($script:SelName -eq "Favorites") {
        $Target = @($script:Servers | Where-Object { $FavoriteCountries -contains $_.Country })
    } else {
        $Target = @($script:Servers | Where-Object { $_.Country -eq $script:SelName })
    }
    if ($Target.Count -eq 0) { $Target = @($script:Servers) }

    if ((Test-Path $BadIpsFile) -and ((Get-Item $BadIpsFile).LastWriteTime -lt (Get-Date).AddHours(-4))) { Remove-Item $BadIpsFile -Force }
    $BadIps = if (Test-Path $BadIpsFile) { @([System.IO.File]::ReadAllLines($BadIpsFile, $Utf8NoBom)) } else { @() }

    if ((Test-Path $GoodServersFile) -and (-not $script:DeepPortScan)) {
        $SavedLines = @([System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom) | Where-Object { $_.Trim() -ne "" })
        foreach ($Line in $SavedLines) {
            if ($script:AbortToMenu -or (Test-AbortToMenu)) { return $false }
            $Parts = $Line -split "\|"
            $Ep = $Parts[0].Trim()
            $CName = if ($Parts.Count -gt 1) { $Parts[1].Trim() } else { "Unknown" }
            $IpOnly = ($Ep -split ":")[0]
            $PortOnly = [int](($Ep -split ":")[1])

            $CountryMatches = ($script:SelName -eq "All") -or
                              ($script:SelName -eq "Favorites" -and ($FavoriteCountries -contains $CName)) -or
                              ($CName -eq $script:SelName)

            if ($CountryMatches -and ($BadIps -notcontains $IpOnly)) {
                $Alive = @([MemReader]::FastScanPorts([string[]]@($IpOnly), [int[]]@($PortOnly), $ScanTimeoutMs, $EnableTlsFilter))
                if ($Alive.Count -eq 0) {
                    Update-ServerScore $Ep -5
                    Remove-GoodServer $IpOnly
                    Add-BadIp $IpOnly
                    continue
                }

                $ScoreVal = Get-ServerScore $Ep
                $SingleCandidate = @([PSCustomObject]@{ Endpoint = $Ep; Country = "$CName | Score: $ScoreVal" })
                if (Try-EndpointRace $SingleCandidate) { return $true }
                if ($script:AbortToMenu) { return $false }
                Update-ServerScore $Ep -5
                Remove-GoodServer $IpOnly
                Add-BadIp $IpOnly
            }
        }
    }

    $CleanTarget = @($Target | Where-Object { $BadIps -notcontains $_.IP })
    if ($CleanTarget.Count -eq 0) { $CleanTarget = @($Target) }

    $PoolItems = @($CleanTarget | Get-Random -Count ([Math]::Min(100, $CleanTarget.Count)))
    [string[]]$PoolIps = @($PoolItems | ForEach-Object { $_.IP })

    $StandardPorts = @(443, 995, 5555, 1194, 992, 1764, 1598, 1376, 1472, 1856, 1730, 1691, 1226)
    $AllPorts = @(
        443, 995, 5555, 1194, 992, 8443, 8080, 8888, 3128, 1701, 4500, 500,
        1195, 1196, 1197, 1198, 1226, 1234, 1250, 1280, 1324, 1332, 1341, 1349,
        1376, 1418, 1434, 1437, 1441, 1470, 1472, 1474, 1477, 1518, 1525, 1588,
        1594, 1598, 1648, 1661, 1671, 1691, 1730, 1744, 1756, 1758, 1761, 1764,
        1772, 1774, 1787, 1790, 1835, 1852, 1856, 1904, 1911, 1944, 1963, 9995
    )

    $RawPorts = if ($script:DeepPortScan) { $AllPorts } else { $StandardPorts }
    [int[]]$Ports = Get-PrioritizedPorts $RawPorts
    $TlsTag = if ($EnableTlsFilter) { "+ TLS-фильтр" } else { "TCP" }
    $ModeText = if ($script:DeepPortScan) { "ГЛУБОКОЕ сканирование ($($Ports.Count) портов, $TlsTag)" } else { "Быстрое сканирование ($($Ports.Count) портов, $TlsTag)" }

    Write-Host "$ModeText по $($PoolIps.Count) серверам ($($script:SelName))... [C — смена страны]" -ForegroundColor Cyan
    $OpenEndpoints = @([MemReader]::FastScanPorts($PoolIps, $Ports, $ScanTimeoutMs, $EnableTlsFilter))
    $script:DeepPortScan = $false
    if ($script:AbortToMenu -or (Test-AbortToMenu)) { return $false }

    if ($OpenEndpoints.Count -eq 0) {
        Write-Host "Открытых портов не найдено." -ForegroundColor Yellow
        if (-not $script:LastRefreshTime -or ((Get-Date) - $script:LastRefreshTime).TotalSeconds -ge 30) {
            if ([MemReader]::ClickRefreshButton($Proc.Id)) {
                $script:LastRefreshTime = Get-Date
                Write-Host "Нажали Refresh List в плагине. Ждем 8 сек загрузки списка..." -ForegroundColor Cyan
                for ($w = 1; $w -le 8; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
            } else {
                Write-Host "Окно плагина VPN Gate закрыто (используется слепок, если доступен)..." -ForegroundColor Yellow
                for ($w = 1; $w -le 5; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
            }
        } else {
            Write-Host "Ожидаем перезагрузки списка в плагине (пауза 5 сек)..." -ForegroundColor Gray
            for ($w = 1; $w -le 5; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
        }
        return $false
    }

    $PortStats = $OpenEndpoints | ForEach-Object {
        $EpOnly = ($_ -split "\|")[0]
        ($EpOnly -split ":")[1]
    } | Group-Object | Sort-Object Count -Descending | ForEach-Object { "$($_.Name) ($($_.Count) шт.)" }

    Write-Host "`nНайдено открытых портов: $($OpenEndpoints.Count)" -ForegroundColor Green
    Write-Host "  Рабочие порты: $($PortStats -join ', ')" -ForegroundColor Cyan
    Write-Host "  Топ-10 самых быстрых узлов:" -ForegroundColor Gray

    $PreviewIdx = 1
    foreach ($Prev in ($OpenEndpoints | Select-Object -First 10)) {
        $PParts = $Prev -split "\|"
        $PEp = $PParts[0]
        $PPing = if ($PParts.Count -gt 1) { "$($PParts[1]) ms" } else { "?" }
        $PIp = ($PEp -split ":")[0]
        $PSrv = $Target | Where-Object { $_.IP -eq $PIp } | Select-Object -First 1
        $PCName = if ($PSrv) { $PSrv.Country } else { "Unknown" }
        Write-Host ("    {0,2}. {1,-22} | {2,-18} | Ping: {3}" -f $PreviewIdx, $PEp, $PCName, $PPing) -ForegroundColor DarkGray
        $PreviewIdx++
    }
    Write-Host ""

    $AllCandidates = foreach ($Item in ($OpenEndpoints | Select-Object -First 15)) {
        $Parts = $Item -split "\|"
        $Ep = $Parts[0]; $PingMs = if ($Parts.Count -gt 1) { "$($Parts[1]) ms" } else { "?" }
        $IpOnly = ($Ep -split ":")[0]
        $SrvObj = $Target | Where-Object { $_.IP -eq $IpOnly } | Select-Object -First 1
        $CName = if ($SrvObj) { $SrvObj.Country } else { "Unknown" }
        [PSCustomObject]@{ Endpoint = $Ep; Country = "$CName ($PingMs)"; IP = $IpOnly }
    }

    $CandidateList = @($AllCandidates)
    for ($idx = 0; $idx -lt $CandidateList.Count; $idx += $RaceConcurrency) {
        if ($script:AbortToMenu -or (Test-AbortToMenu)) { return $false }
        $EndIdx = [Math]::Min($idx + $RaceConcurrency - 1, $CandidateList.Count - 1)
        $Batch = @($CandidateList[$idx..$EndIdx])

        if (Try-EndpointRace $Batch) { return $true }
        if ($script:AbortToMenu) { return $false }

        foreach ($Failed in $Batch) { Add-BadIp $Failed.IP }
    }

    if (-not $script:LastRefreshTime -or ((Get-Date) - $script:LastRefreshTime).TotalSeconds -ge 30) {
        if ([MemReader]::ClickRefreshButton($Proc.Id)) {
            $script:LastRefreshTime = Get-Date
            Write-Host "Пул исчерпан. Нажали Refresh List и ждем 8 сек..." -ForegroundColor Yellow
            for ($w = 1; $w -le 8; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
        }
    }
    return $false
}
$script:CurrentEndpoint = ""
$script:LastConnSummary = ""
$script:LastSpeedMbps   = 0.0
$script:ConnectedAt     = Get-Date
$script:LastSpeedCheck  = Get-Date
$script:BaseRxBytes     = 0L
$script:BaseTxBytes     = 0L
$script:AbortToMenu     = $false
$script:DeepPortScan    = $false

try {
    while ($true) {
        while (-not (Connect-BestVpn)) {
            if ($script:TrayAction -eq "EXIT") { throw "UserExit" }
            if ($script:AbortToMenu -or $script:TrayAction -eq "C") {
                $script:TrayAction = ""
                Write-Host "`n[Прервано] Возврат в меню выбора страны..." -ForegroundColor Yellow
                Select-TargetCountry $true
                $script:AbortToMenu = $false
                continue
            }
            if ($script:TrayAction -eq "P") {
                $script:TrayAction = ""
                $script:DeepPortScan = $true
            }
            Start-Sleep -Seconds 2
        }

        try {
            $Adapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -match "VPN Client Adapter" -and $_.Name -match [regex]::Escape($NicName) } | Select-Object -First 1
            if ($Adapter) {
                $NetStat = Get-NetAdapterStatistics -Name $Adapter.Name -ErrorAction SilentlyContinue
                if ($NetStat) {
                    $script:BaseRxBytes = [long]$NetStat.ReceivedBytes
                    $script:BaseTxBytes = [long]$NetStat.SentBytes
                }
            }
        } catch { }

        $script:LastSpeedCheck = Get-Date
        Set-KillSwitch $false
        Play-Alert "OK"
        Set-TrayStatus "OK" "VPN Активен: $($script:CurrentEndpoint)"
        Show-TrayBalloon "VPN Подключен" "$($script:LastConnSummary)" $false

        if (-not $EnableWatchdog) { Start-Sleep -Seconds 3; break }

        $FavHint = ""
        for ($f = 0; $f -lt [Math]::Min(9, $FavoriteCountries.Count); $f++) {
            $FavHint += "[$($f + 1)] $($FavoriteCountries[$f]) "
        }

        if ($MinimizeToTray -and $script:ConsoleVisible) {
            Write-Host "`n[Трей] Окно свернуто в системный трей. Двойной клик по иконке щита вернет консоль." -ForegroundColor DarkCyan
            Start-Sleep -Seconds 2
            $script:ConsoleVisible = $false
            [MemReader]::SetConsoleVisibility($false)
        } else {
            Write-Host "`n[Watchdog] Активен ($WatchdogInterval сек). Клавиши: [N] След. | [P] 60 портов | [C] Страна | [S] Статистика | [A] Автозапуск | [R] Сброс" -ForegroundColor Cyan
            if ($FavHint -ne "") { Write-Host "Быстрый выбор избранных стран: $FavHint" -ForegroundColor DarkGray }
        }

        while ($true) {
            $WaitEnd = (Get-Date).AddSeconds($WatchdogInterval)
            $ForceSwitch = $false
            while ((Get-Date) -lt $WaitEnd) {
                [System.Windows.Forms.Application]::DoEvents()
                if ($script:TrayAction -eq "EXIT") { throw "UserExit" }

                $KeyAction = $script:TrayAction
                $script:TrayAction = ""

                if ($KeyAction -eq "") {
                    try {
                        if ([Console]::KeyAvailable) {
                            $KeyInfo = [Console]::ReadKey($true)
                            $K = $KeyInfo.Key
                            $Ch = [string]$KeyInfo.KeyChar
                            if ($K -eq "N") { $KeyAction = "N" }
                            elseif ($K -eq "P") { $KeyAction = "P" }
                            elseif ($K -eq "C" -or $K -eq "M") { $KeyAction = "C" }
                            elseif ($K -eq "S") { $KeyAction = "S" }
                            elseif ($K -eq "A") { $KeyAction = "A" }
                            elseif ($K -eq "R") { $KeyAction = "R" }
                            elseif ($Ch -match "^[1-9]$") { $KeyAction = "FAV_$Ch" }
                        }
                    } catch { }
                }

                if ($KeyAction -eq "N") {
                    Write-Host "`n[Команда N] Меняем сервер..." -ForegroundColor Yellow
                    if ($script:CurrentEndpoint -ne "") {
                        Update-ServerScore $script:CurrentEndpoint -4
                        Remove-GoodServer $script:CurrentEndpoint
                        Add-BadIp (($script:CurrentEndpoint -split ":")[0])
                    }
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "P") {
                    Write-Host "`n[Команда P] Глубокий поиск по 60 портам..." -ForegroundColor Magenta
                    $script:DeepPortScan = $true
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "C") {
                    Write-Host "`n[Команда C] Выбор страны..." -ForegroundColor Yellow
                    Select-TargetCountry $true
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "S") {
                    Show-SessionStats
                } elseif ($KeyAction -eq "A") {
                    Toggle-WindowsAutostart
                } elseif ($KeyAction -eq "R") {
                    if (Test-Path $BadIpsFile) { Remove-Item $BadIpsFile -Force }
                    if (Test-Path $GoodServersFile) { Remove-Item $GoodServersFile -Force }
                    if (Test-Path $ServerScoresFile) { Remove-Item $ServerScoresFile -Force }
                    Write-Host "`n[Команда R] Черный, белый списки и рейтинг серверов очищены!" -ForegroundColor Green
                } elseif ($KeyAction -match "^FAV_([1-9])$") {
                    $FavIdx = [int]$Matches[1] - 1
                    if ($FavIdx -lt $FavoriteCountries.Count) {
                        $script:SelName = $FavoriteCountries[$FavIdx]
                        [System.IO.File]::WriteAllText($ConfigCountryFile, $script:SelName, $Utf8NoBom)
                        Write-Host "`n[Быстрый выбор] Переключаемся на страну: $($script:SelName)" -ForegroundColor Green
                        Show-TrayBalloon "Смена страны" "Поиск серверов: $($script:SelName)" $false
                        $ForceSwitch = $true; break
                    }
                }
                Start-Sleep -Milliseconds 150
            }

            if (-not $ForceSwitch) {
                $CheckAcc = if ($script:ActiveAccount) { $script:ActiveAccount } else { $AccountName }
                $St = (& $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $CheckAcc) -join "`n"
                $TcpCheck = @([MemReader]::FastScanPorts([string[]]@("1.1.1.1"), [int[]]@(443), 1500, $false))
                $NetOk = ($TcpCheck.Count -gt 0)
                if (($St -notmatch "Connection Completed|Подключено|Сеанс установлен") -or (-not $NetOk)) {
                    Play-Alert "ERR"
                    Set-TrayStatus "ERR" "VPN: Связь потеряна! Переподключение..."
                    Set-KillSwitch $true
                    if ($script:CurrentEndpoint -ne "") { Update-ServerScore $script:CurrentEndpoint -6 }
                    Show-TrayBalloon "Связь VPN потеряна" "Выполняется поиск нового сервера..." $true
                    Write-Host "`n[Watchdog] Связь потеряна! Ищем новый сервер..." -ForegroundColor Red
                    $ForceSwitch = $true
                } else {
                    if ($script:CurrentEndpoint -ne "") { Update-ServerScore $script:CurrentEndpoint 0.5 }

                    if (((Get-Date) - $script:LastSpeedCheck).TotalMinutes -ge $SpeedCheckIntervalMin) {
                        $script:LastSpeedCheck = Get-Date
                        $CurMbps = Test-BackgroundSpeed
                        if ($CurMbps -gt 0 -and $CurMbps -lt $MinSpeedMbps) {
                            Play-Alert "ERR"
                            Update-ServerScore $script:CurrentEndpoint -3
                            Show-TrayBalloon "Падение скорости VPN ($CurMbps Мбит/с)" "Переключаемся на более быстрый сервер..." $true
                            Write-Host "`n[Speed Watchdog] Скорость упала до $CurMbps Мбит/с (порог $MinSpeedMbps). Меняем сервер..." -ForegroundColor Yellow
                            $ForceSwitch = $true
                        }
                    }
                }
            }

            if ($ForceSwitch) { break }
        }
    }
} catch {
    if ($_.Exception.Message -ne "UserExit") {
        [MemReader]::SetConsoleVisibility($true)
        Write-Host "`nКритическая ошибка: $($_.Exception.Message)" -ForegroundColor Red
        Start-Sleep -Seconds 5
    }
} finally {
    Set-KillSwitch $false
    if ($script:AppliedRoutes) {
        foreach ($Net in $script:AppliedRoutes) { route delete $Net 2>$null | Out-Null }
    }
    if ($script:TrayIcon) {
        $script:TrayIcon.Visible = $false
        $script:TrayIcon.Dispose()
    }
}
