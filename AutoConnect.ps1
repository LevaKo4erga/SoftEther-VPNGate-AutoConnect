param(
    [switch]$Silent,
    [ValidateSet("Auto", "RU", "EN")]
    [string]$Lang = ""
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$ConfigFile = Join-Path $PSScriptRoot "config.json"

$script:Strings = @{
    RU = @{
        ConfigCreated       = "Создан файл настроек config.json"
        MissingCoreFiles    = "Ошибка: проверьте наличие MemReader.cs и vpncmd.exe"
        StartingSoftEther   = "Запускаем SoftEther VPN Client Manager..."
        SoftEtherFailed     = "Не удалось запустить SoftEther."
        MirrorLoaded        = "  -> [Зеркало] Подгружено серверов из резервного источника: {0}"
        OpenPluginPrompt    = "Откройте окно 'VPN Gate Public VPN Relay Servers' в SoftEther (или включите EnableMirrorFallback)..."
        CountriesHeader     = "`n=== ДОСТУПНЫЕ СТРАНЫ ==="
        AllForeignCountries = "  [0] Все страны ({0})"
        FavoriteCountries   = "  [F] Избранные страны ({0})"
        CountryPromptWait   = "`nПрошлый выбор: [{0}]. Нажмите любую клавишу за 4 сек, чтобы сменить..."
        CountryInputPrompt  = "Введите номер страны (0 — все, F — избранные)"
        ActiveFilter        = "Активный фильтр: {0}"
        GuiTitle            = "Настройки SoftEther VPN Gate AutoConnect"
        GuiLangLabel        = "Язык интерфейса (Language):"
        GuiLangAuto         = "Auto (Системный)"
        GuiChkWatchdog      = "Включить Watchdog (контроль обрывов и скорости)"
        GuiChkTray          = "Сворачивать окно в системный трей после подключения"
        GuiChkSplit         = "Split Tunneling (локальные сайты и домены мимо VPN)"
        GuiChkKill          = "Kill Switch (блокировать интернет при обрыве VPN)"
        GuiChkDpi           = "Маскировка DPI (HTTPS-заголовки + случайный MAC)"
        GuiChkMirrors       = "Фоновая загрузка серверов с зеркал (без окна плагина)"
        GuiChkSound         = "Звуковые оповещения при подключении и обрыве"
        GuiLblSpeed         = "Мин. скорость (Мбит/с):"
        GuiLblRace          = "Гонка узлов (1-5):"
        GuiLblFav           = "Избранные страны (через запятую):"
        GuiLblDom           = "Домены для Split Tunneling (мимо VPN, по одному на строку):"
        GuiBtnSave          = "Сохранить и применить"
        GuiBtnCancel        = "Отмена"
        BalloonSavedTitle   = "Настройки сохранены"
        BalloonSavedText    = "Параметры и список доменов успешно применены."
        TrayTooltipSearch   = "VPN Gate AutoConnect — Поиск..."
        TrayShowHide        = "Показать / скрыть окно лога"
        TrayStats           = "Статистика сессии [S]"
        TraySettings        = "Настройки (GUI)..."
        TrayNext            = "Следующий сервер [N]"
        TrayDeep            = "Глубокий поиск по 60 портам [P]"
        TrayCountry         = "Сменить страну [C]"
        TrayAutostart       = "Автозапуск с Windows [A] (вкл/выкл)"
        TrayExit            = "Выход (отключить Kill Switch)"
		TrayStop            = "Стоп / Пауза VPN [X]"
        TrayResume          = "Возобновить поиск VPN [X]"
        TrayHelp            = "Помощь / Справка [H]"
        TrayPaused          = "VPN Остановлен (Пауза)"
        AutostartOffTitle   = "Автозапуск отключен"
        AutostartOffText    = "Задача удалена из Планировщика Windows."
        AutostartOffLog     = "`n[Автозапуск] Задача удалена из Планировщика Windows."
        AutostartOnTitle    = "Автозапуск включен"
        AutostartOnText     = "VPN будет запускаться тихо при входе в Windows без UAC."
        AutostartOnLog      = "`n[Автозапуск] Успешно добавлено в Планировщик Windows (тихий запуск без UAC)."
        SplitApplied        = "  -> [Split Tunneling] Применено {0} маршрутов (доменов: {1}, шлюз {2})."
        KillSwitchBlocked   = "  [Kill Switch] Исходящий трафик мимо VPN заблокирован."
        UnitGB              = "{0:N2} ГБ"
        UnitMB              = "{0:N2} МБ"
        UnitKB              = "{0:N1} КБ"
        UnitB               = "{0} Б"
        UptimeFormat        = "{0:D2}ч {1:D2}м {2:D2}с"
        StatsBody           = "Сервер: {0} ({1})`nАптайм: {2} | Скачано: {3} | Отдано: {4}"
        StatsLogHeader      = "`n[Статистика сессии]`n{0}"
        StatsBalloonTitle   = "Статистика VPN сессии"
        CheckingSpeed       = "  -> Проверяем внешний IP и скорость канала..."
        ExternalIpSpeed     = "  -> Внешний IP: {0} ({1}) | Скорость: {2} Мбит/с"
        SpeedBelowThreshold = "  -> Скорость ниже порога ({0} Мбит/с), ищем быстрее..."
        SpeedUnit           = "Мбит/с"
        TunnelNoTraffic     = "  -> Туннель не пропускает трафик, пропускаем сервер..."
        RaceTrying          = "  -> [Гонка {0}/{1}] Пробуем {2} [{3}]... ([C] — меню)"
        ConnectedOk         = "[OK] ПОДКЛЮЧЕНО к {0} [{1}] (профиль {2})!"
        TraySearching       = "VPN Gate AutoConnect — Поиск сервера..."
        TlsFilterTag        = "+ TLS-фильтр"
        DeepScanMode        = "ГЛУБОКОЕ сканирование ({0} портов, {1})"
        FastScanMode        = "Быстрое сканирование ({0} портов, {1})"
        ScanProgress        = "{0} по {1} серверам ({2})... [C — смена страны]"
        NoOpenPorts         = "Открытых портов не найдено."
        RefreshClicked      = "Нажали Refresh List в плагине. Ждем 8 сек загрузки списка..."
        PluginClosedHint    = "Окно плагина VPN Gate закрыто (используется слепок/зеркала)..."
        WaitingPluginReload = "Ожидаем перезагрузки списка в плагине (пауза 5 сек)..."
        PortCountItem       = "{0} ({1} шт.)"
        OpenPortsFound      = "`nНайдено открытых портов: {0}"
        WorkingPorts        = "  Рабочие порты: {0}"
        Top10Nodes          = "  Топ-10 самых быстрых узлов:"
        PoolExhausted       = "Пул исчерпан. Нажали Refresh List и ждем 8 сек..."
        AbortedToMenu       = "`n[Прервано] Возврат в меню выбора страны..."
        TrayVpnActive       = "VPN Активен: {0}"
        BalloonVpnConnected = "VPN Подключен"
        TrayMinimizedLog    = "`n[Трей] Окно свернуто в системный трей. Двойной клик по иконке щита вернет консоль."
        WatchdogActiveHint  = "`n[Watchdog] Активен ({0} сек). Клавиши: [N] След. | [P] 60 портов | [C] Страна | [S] Статистика | [A] Автозапуск | [R] Сброс"
        FavQuickSelectHint  = "Быстрый выбор избранных стран: {0}"
        CmdNextLog          = "`n[Команда N] Меняем сервер..."
        CmdDeepLog          = "`n[Команда P] Глубокий поиск по 60 портам..."
        CmdCountryLog       = "`n[Команда C] Выбор страны..."
        CmdResetLog         = "`n[Команда R] Черный, белый списки и рейтинг серверов очищены!"
        QuickFavLog         = "`n[Быстрый выбор] Переключаемся на страну: {0}"
        BalloonCountryTitle = "Смена страны"
        BalloonCountryText  = "Поиск серверов: {0}"
        TrayConnLost        = "VPN: Связь потеряна! Переподключение..."
        BalloonLostTitle    = "Связь VPN потеряна"
        BalloonLostText     = "Выполняется поиск нового сервера..."
        WatchdogLostLog     = "`n[Watchdog] Связь потеряна! Ищем новый сервер..."
        BalloonSlowTitle    = "Падение скорости VPN ({0} Мбит/с)"
        BalloonSlowText     = "Переключаемся на более быстрый сервер..."
        WatchdogSlowLog     = "`n[Speed Watchdog] Скорость упала до {0} Мбит/с (порог {1}). Меняем сервер..."
        CriticalError       = "`nКритическая ошибка: {0}"
		PausedLog           = "`n[Пауза] Поиск и VPN остановлены. Нажмите [X] или выберите 'Возобновить' в трее."
        ResumedLog          = "`n[Старт] Возобновляем поиск VPN-сервера..."
        BalloonPausedTitle  = "VPN на паузе"
        BalloonPausedText   = "Поиск остановлен, соединение разорвано."
        HelpTitle           = "Справка — SoftEther VPN Gate AutoConnect"
        HelpBtnClose        = "Закрыть"
        HelpText            = "ГОРЯЧИЕ КЛАВИШИ (в окне консоли):`r`n  [N] — Переключиться на следующий сервер`r`n  [P] — Глубокий поиск по 60 портам`r`n  [C] — Сменить страну`r`n  [X] — Стоп / Возобновить поиск VPN`r`n  [S] — Показать статистику сессии (аптайм и трафик)`r`n  [A] — Вкл/выкл автозапуск с Windows (без UAC)`r`n  [R] — Сбросить черный/белый списки и рейтинг узлов`r`n  [H] — Открыть эту справку`r`n  [1-9] — Быстрый выбор избранной страны`r`n`r`nЦВЕТА ИКОНКИ В ТРЕЕ:`r`n  • Зеленый — VPN подключен и работает`r`n  • Желтый — Идет поиск и тестирование серверов`r`n  • Красный — Связь потеряна или включена Пауза`r`n`r`nПОЛЕЗНЫЕ ФАЙЛЫ В ПАПКЕ СКРИПТА:`r`n  • config.json — основные параметры`r`n  • bypass_domains.txt — сайты в обход VPN (Split Tunneling)`r`n  • bypass_routes.txt — подсети в обход VPN (CIDR)"
    }
    EN = @{
        ConfigCreated       = "Created configuration file config.json"
        MissingCoreFiles    = "Error: verify that MemReader.cs and vpncmd.exe exist"
        StartingSoftEther   = "Starting SoftEther VPN Client Manager..."
        SoftEtherFailed     = "Failed to start SoftEther."
        MirrorLoaded        = "  -> [Mirror] Loaded servers from backup source: {0}"
        OpenPluginPrompt    = "Open 'VPN Gate Public VPN Relay Servers' window in SoftEther (or enable EnableMirrorFallback)..."
        CountriesHeader     = "`n=== AVAILABLE COUNTRIES ==="
        AllForeignCountries = "  [0] All countries ({0})"
        FavoriteCountries   = "  [F] Favorite countries ({0})"
        CountryPromptWait   = "`nLast choice: [{0}]. Press any key within 4 sec to change..."
        CountryInputPrompt  = "Enter country number (0 — all, F — favorites)"
        ActiveFilter        = "Active filter: {0}"
        GuiTitle            = "SoftEther VPN Gate AutoConnect Settings"
        GuiLangLabel        = "Interface Language:"
        GuiLangAuto         = "Auto (System)"
        GuiChkWatchdog      = "Enable Watchdog (disconnect & speed monitoring)"
        GuiChkTray          = "Minimize window to system tray after connecting"
        GuiChkSplit         = "Split Tunneling (bypass VPN for listed domains)"
        GuiChkKill          = "Kill Switch (block internet if VPN drops)"
        GuiChkDpi           = "DPI Masking (HTTPS headers + random MAC)"
        GuiChkMirrors       = "Background server fetch from mirrors (no plugin window)"
        GuiChkSound         = "Sound alerts on connect and disconnect"
        GuiLblSpeed         = "Min. speed (Mbps):"
        GuiLblRace          = "Node race (1-5):"
        GuiLblFav           = "Favorite countries (comma-separated):"
        GuiLblDom           = "Split Tunneling domains (bypass VPN, one per line):"
        GuiBtnSave          = "Save and Apply"
        GuiBtnCancel        = "Cancel"
        BalloonSavedTitle   = "Settings Saved"
        BalloonSavedText    = "Settings and domain bypass list have been applied."
        TrayTooltipSearch   = "VPN Gate AutoConnect — Searching..."
        TrayShowHide        = "Show / Hide Log Window"
        TrayStats           = "Session Statistics [S]"
        TraySettings        = "Settings (GUI)..."
        TrayNext            = "Next Server [N]"
        TrayDeep            = "Deep Scan (60 ports) [P]"
        TrayCountry         = "Change Country [C]"
        TrayAutostart       = "Start with Windows [A] (on/off)"
        TrayExit            = "Exit (disable Kill Switch)"
        AutostartOffTitle   = "Autostart Disabled"
        AutostartOffText    = "Task removed from Windows Task Scheduler."
        AutostartOffLog     = "`n[Autostart] Task removed from Windows Task Scheduler."
        AutostartOnTitle    = "Autostart Enabled"
        AutostartOnText     = "VPN will start silently on Windows logon without UAC."
        AutostartOnLog      = "`n[Autostart] Added to Windows Task Scheduler (silent start without UAC)."
        SplitApplied        = "  -> [Split Tunneling] Applied {0} routes (domains: {1}, gateway {2})."
        KillSwitchBlocked   = "  [Kill Switch] Outbound traffic outside VPN is blocked."
        UnitGB              = "{0:N2} GB"
        UnitMB              = "{0:N2} MB"
        UnitKB              = "{0:N1} KB"
        UnitB               = "{0} B"
        UptimeFormat        = "{0:D2}h {1:D2}m {2:D2}s"
        StatsBody           = "Server: {0} ({1})`nUptime: {2} | Downloaded: {3} | Uploaded: {4}"
        StatsLogHeader      = "`n[Session Statistics]`n{0}"
        StatsBalloonTitle   = "VPN Session Statistics"
        CheckingSpeed       = "  -> Checking external IP and channel speed..."
        ExternalIpSpeed     = "  -> External IP: {0} ({1}) | Speed: {2} Mbps"
        SpeedBelowThreshold = "  -> Speed is below threshold ({0} Mbps), searching for a faster one..."
        SpeedUnit           = "Mbps"
        TunnelNoTraffic     = "  -> Tunnel is not passing traffic, skipping server..."
        RaceTrying          = "  -> [Race {0}/{1}] Trying {2} [{3}]... ([C] — menu)"
        ConnectedOk         = "[OK] CONNECTED to {0} [{1}] (profile {2})!"
        TraySearching       = "VPN Gate AutoConnect — Searching for server..."
        TlsFilterTag        = "+ TLS filter"
        DeepScanMode        = "DEEP scan ({0} ports, {1})"
        FastScanMode        = "Fast scan ({0} ports, {1})"
        ScanProgress        = "{0} across {1} servers ({2})... [C — change country]"
        NoOpenPorts         = "No open ports found."
        RefreshClicked      = "Clicked Refresh List in plugin. Waiting 8 sec for list to load..."
        PluginClosedHint    = "VPN Gate plugin window is closed (using snapshot/mirrors)..."
        WaitingPluginReload = "Waiting for plugin list reload (5 sec pause)..."
        PortCountItem       = "{0} ({1})"
        OpenPortsFound      = "`nOpen ports found: {0}"
        WorkingPorts        = "  Working ports: {0}"
        Top10Nodes          = "  Top 10 fastest nodes:"
        PoolExhausted       = "Pool exhausted. Clicked Refresh List and waiting 8 sec..."
        AbortedToMenu       = "`n[Aborted] Returning to country selection menu..."
        TrayVpnActive       = "VPN Active: {0}"
        BalloonVpnConnected = "VPN Connected"
        TrayMinimizedLog    = "`n[Tray] Window minimized to system tray. Double-click the shield icon to restore console."
        WatchdogActiveHint  = "`n[Watchdog] Active ({0} sec). Keys: [N] Next | [P] 60 ports | [C] Country | [S] Stats | [A] Autostart | [R] Reset"
        FavQuickSelectHint  = "Quick select favorite countries: {0}"
        CmdNextLog          = "`n[Command N] Switching server..."
        CmdDeepLog          = "`n[Command P] Deep scan across 60 ports..."
        CmdCountryLog       = "`n[Command C] Selecting country..."
        CmdResetLog         = "`n[Command R] Blacklist, whitelist and server scores cleared!"
        QuickFavLog         = "`n[Quick Select] Switching to country: {0}"
        BalloonCountryTitle = "Changing Country"
        BalloonCountryText  = "Searching servers in: {0}"
        TrayConnLost        = "VPN: Connection lost! Reconnecting..."
        BalloonLostTitle    = "VPN Connection Lost"
        BalloonLostText     = "Searching for a new server..."
        WatchdogLostLog     = "`n[Watchdog] Connection lost! Searching for a new server..."
        BalloonSlowTitle    = "VPN Speed Drop ({0} Mbps)"
        BalloonSlowText     = "Switching to a faster server..."
        WatchdogSlowLog     = "`n[Speed Watchdog] Speed dropped to {0} Mbps (threshold {1}). Switching server..."
        CriticalError       = "`nCritical error: {0}"
		TrayStop            = "Stop / Pause VPN [X]"
        TrayResume          = "Resume VPN Search [X]"
        TrayHelp            = "Help / Guide [H]"
        TrayPaused          = "VPN Stopped (Paused)"
        PausedLog           = "`n[Paused] VPN search and connection stopped. Press [X] or click 'Resume' in tray."
        ResumedLog          = "`n[Resume] Resuming VPN server search..."
        BalloonPausedTitle  = "VPN Paused"
        BalloonPausedText   = "Search stopped and active tunnel disconnected."
        HelpTitle           = "Help — SoftEther VPN Gate AutoConnect"
        HelpBtnClose        = "Close"
        HelpText            = "HOTKEYS (in console window):`r`n  [N] — Switch to next server`r`n  [P] — Deep scan across 60 ports`r`n  [C] — Change country`r`n  [X] — Stop / Resume VPN search`r`n  [S] — Show session statistics (uptime & traffic)`r`n  [A] — Toggle Windows autostart (no UAC)`r`n  [R] — Reset blacklist, whitelist and server scores`r`n  [H] — Open this help window`r`n  [1-9] — Quick select favorite country`r`n`r`nTRAY ICON COLORS:`r`n  • Green — VPN connected and active`r`n  • Yellow — Scanning and testing servers`r`n  • Red — Connection lost or Paused`r`n`r`nCONFIG FILES IN SCRIPT FOLDER:`r`n  • config.json — main settings`r`n  • bypass_domains.txt — domains bypassing VPN (Split Tunneling)`r`n  • bypass_routes.txt — subnets bypassing VPN (CIDR)"
    }
}

$script:CurrentLang = "EN"

function Resolve-AppLanguage([string]$ConfiguredLang) {
    $Target = if (-not [string]::IsNullOrWhiteSpace($Lang)) { $Lang } elseif (-not [string]::IsNullOrWhiteSpace($ConfiguredLang)) { $ConfiguredLang } else { "Auto" }
    if ($Target -eq "RU" -or $Target -eq "EN") {
        $script:CurrentLang = $Target
    } else {
        $Iso = (Get-Culture).TwoLetterISOLanguageName
        $script:CurrentLang = if ($Iso -eq "ru") { "RU" } else { "EN" }
    }
}

function T {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(ValueFromRemainingArguments = $true)][object[]]$Args
    )
    $Dict = $script:Strings[$script:CurrentLang]
    $Text = if ($Dict.ContainsKey($Key)) { $Dict[$Key] } elseif ($script:Strings["EN"].ContainsKey($Key)) { $script:Strings["EN"][$Key] } else { $Key }
    if ($Args -and $Args.Count -gt 0) {
        return ($Text -f $Args)
    }
    return $Text
}
$DefaultConfig = [ordered]@{
    Language              = "Auto"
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
    EnableMirrorFallback  = $true
    MinimizeToTray        = $true
}

if (-not (Test-Path $ConfigFile)) {
    Resolve-AppLanguage "Auto"
    [System.IO.File]::WriteAllText($ConfigFile, ($DefaultConfig | ConvertTo-Json -Depth 3), $Utf8NoBom)
    Write-Host (T "ConfigCreated") -ForegroundColor DarkCyan
}

function Load-AppConfig {
    $Cfg = Get-Content $ConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $script:Language              = if (-not [string]::IsNullOrWhiteSpace($Cfg.Language)) { $Cfg.Language } else { "Auto" }
    Resolve-AppLanguage $script:Language
    $script:AccountName           = $Cfg.AccountName
    $script:SoftEtherDir          = $Cfg.SoftEtherDir
    $script:NicName               = $Cfg.NicName
    $script:EnableWatchdog        = [bool]$Cfg.EnableWatchdog
    $script:WatchdogInterval      = [int]$Cfg.WatchdogInterval
    $script:SpeedCheckIntervalMin = if ($null -ne $Cfg.SpeedCheckIntervalMin -and [int]$Cfg.SpeedCheckIntervalMin -ge 1) { [int]$Cfg.SpeedCheckIntervalMin } else { 10 }
    $script:MinSpeedMbps          = [double]$Cfg.MinSpeedMbps
    $script:ScanTimeoutMs         = if ($null -ne $Cfg.ScanTimeoutMs -and [int]$Cfg.ScanTimeoutMs -ge 100) { [int]$Cfg.ScanTimeoutMs } else { 450 }
    $script:EnableSoundAlerts     = [bool]$Cfg.EnableSoundAlerts
    $script:EnableTlsFilter       = if ($null -ne $Cfg.EnableTlsFilter) { [bool]$Cfg.EnableTlsFilter } else { $false }
    $script:EnableDpiMasking      = if ($null -ne $Cfg.EnableDpiMasking) { [bool]$Cfg.EnableDpiMasking } else { $true }
    $script:RaceConcurrency       = if ($null -ne $Cfg.RaceConcurrency -and [int]$Cfg.RaceConcurrency -ge 1) { [int]$Cfg.RaceConcurrency } else { 3 }
    $script:RandomizeMac          = if ($null -ne $Cfg.RandomizeMac) { [bool]$Cfg.RandomizeMac } else { $true }
    $script:CustomDns             = if ($null -ne $Cfg.CustomDns) { @($Cfg.CustomDns) } else { @("1.1.1.1", "9.9.9.9") }
    $script:FavoriteCountries     = if ($null -ne $Cfg.FavoriteCountries) { @($Cfg.FavoriteCountries) } else { @("Japan", "Netherlands", "Germany") }
    $script:EnableKillSwitch      = if ($null -ne $Cfg.EnableKillSwitch) { [bool]$Cfg.EnableKillSwitch } else { $false }
    $script:EnableSplitTunneling  = if ($null -ne $Cfg.EnableSplitTunneling) { [bool]$Cfg.EnableSplitTunneling } else { $false }
    $script:EnableMirrorFallback  = if ($null -ne $Cfg.EnableMirrorFallback) { [bool]$Cfg.EnableMirrorFallback } else { $true }
    $script:MinimizeToTray        = if ($null -ne $Cfg.MinimizeToTray) { [bool]$Cfg.MinimizeToTray } else { $true }
}

Load-AppConfig

netsh advfirewall firewall delete rule name="VPNGate_AutoConnect_KillSwitch" 2>$null | Out-Null
netsh advfirewall firewall delete rule name="VPNGate_AutoConnect_KillSwitch_AllowSvc" 2>$null | Out-Null
netsh advfirewall firewall delete rule name="VPNGate_AutoConnect_KillSwitch_AllowGui" 2>$null | Out-Null

$script:KillSwitchActive = $false
$script:RealHomeIp = ""
try {
    $GeoInitUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9pcHdoby5pcy8="))
    $HomeInfo = Invoke-RestMethod -Uri $GeoInitUrl -TimeoutSec 4
    if ($HomeInfo.ip) { $script:RealHomeIp = $HomeInfo.ip.Trim() }
} catch { }


$VpnCmdPath        = Join-Path $SoftEtherDir "vpncmd.exe"
$CsPath            = Join-Path $PSScriptRoot "MemReader.cs"

$ConfigCountryFile = Join-Path $PSScriptRoot "last_country.txt"
$BadIpsFile        = Join-Path $PSScriptRoot "bad_ips.txt"
$GoodServersFile   = Join-Path $PSScriptRoot "good_servers.txt"
$PortStatsFile     = Join-Path $PSScriptRoot "port_stats.json"
$ServerScoresFile  = Join-Path $PSScriptRoot "server_scores.json"
$SnapshotFile      = Join-Path $PSScriptRoot "servers_snapshot.json"
$BypassRoutesFile  = Join-Path $PSScriptRoot "bypass_routes.txt"
$BypassDomainsFile = Join-Path $PSScriptRoot "bypass_domains.txt"

if (-not (Test-Path $BypassDomainsFile)) {
    $DefaultDomains = @(
        "gosuslugi.ru",
        "sberbank.ru",
        "online.sberbank.ru",
        "tbank.ru",
        "ozon.ru",
        "wildberries.ru",
        "yandex.ru",
        "ya.ru",
        "vk.com",
        "kinopoisk.ru"
    )
    [System.IO.File]::WriteAllLines($BypassDomainsFile, [string[]]$DefaultDomains, $Utf8NoBom)
}

if (-not (Test-Path $CsPath) -or -not (Test-Path $VpnCmdPath)) {
    Write-Host (T "MissingCoreFiles") -ForegroundColor Red
    Start-Sleep -Seconds 5; exit
}

Add-Type -Path $CsPath -ReferencedAssemblies System.Drawing

$script:ConsoleVisible = -not $Silent
if ($Silent) { [MemReader]::SetConsoleVisibility($false) }

$Proc = Get-Process -Name "vpncmgr*" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $Proc) {
    $GuiExe = Get-ChildItem -Path $SoftEtherDir -Filter "vpncmgr*.exe" | Sort-Object Name -Descending | Select-Object -First 1
    if ($GuiExe) {
        Write-Host (T "StartingSoftEther") -ForegroundColor Cyan
        Start-Process $GuiExe.FullName
        Start-Sleep -Seconds 3
        $Proc = Get-Process -Name "vpncmgr*" -ErrorAction SilentlyContinue | Select-Object -First 1
    }
}
if (-not $Proc) { Write-Host (T "SoftEtherFailed") -ForegroundColor Red; Start-Sleep -Seconds 5; exit }

$Countries = @(
    "Japan", "Korea Republic of", "United States", "Netherlands", "Germany",
    "United Kingdom", "Finland", "France", "Canada", "Singapore", "Taiwan",
    "Hong Kong", "Thailand", "Viet Nam", "India", "Brazil", "Australia",
    "Poland", "Sweden", "Switzerland", "Romania", "Spain", "Italy", "Turkey"
)

function Fetch-ServersFromMirrors {
    if (-not $EnableMirrorFallback) { return @() }
    $WasBlocked = $script:KillSwitchActive
    if ($WasBlocked) { Set-KillSwitch $false }

    $Mirrors = @(
        [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tL2xhc2hpc2gvdnBuZ2F0ZS1zZXJ2ZXJzL21haW4vdnBuZ2F0ZS5jc3Y=")),
        [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9yYXcuZ2l0aHVidXNlcmNvbnRlbnQuY29tL3dheW5lY2hlbjI1MS92cG5nYXRlLWFwaS1jYWNoZS9tYWluL3ZwbmdhdGUuY3N2")),
        [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cDovL3d3dy52cG5nYXRlLm5ldC9hcGkvaXBob25lLw=="))
    )
    $Collected = @()
    try {
        foreach ($Url in $Mirrors) {
            try {
                $Resp = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 6
                if ($Resp.Content -and $Resp.Content.Length -gt 500) {
                    $Lines = $Resp.Content -split "`n"
                    foreach ($L in $Lines) {
                        if ($L -match "^[^#*]" -and $L -match ",") {
                            $Cols = $L -split ","
                            if ($Cols.Count -ge 6) {
                                $IpCand = $Cols[1].Trim()
                                $CountryCand = $Cols[5].Trim()
                                if ($IpCand -match "^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$") {
                                    if ($CountryCand -ne "Russian Federation") {
                                        $MatchedC = if ($Countries -contains $CountryCand) { $CountryCand } else { "Other" }
                                        $Collected += [PSCustomObject]@{ IP = $IpCand; Country = $MatchedC }
                                    }
                                }
                            }
                        }
                    }
                    if ($Collected.Count -gt 10) {
                        Write-Host (T "MirrorLoaded" $Collected.Count) -ForegroundColor DarkCyan
                        return @($Collected | Group-Object IP | ForEach-Object { $_.Group[0] })
                    }
                }
            } catch { }
        }
    } finally {
        if ($WasBlocked) { Set-KillSwitch $true }
    }
    return @()
}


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
        return ,$Unique
    }

    if ((Test-Path $SnapshotFile) -and ((Get-Item $SnapshotFile).LastWriteTime -gt (Get-Date).AddHours(-3))) {
        try {
            $Snap = Get-Content $SnapshotFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Snap -and $Snap.Count -gt 5) { return ,$Snap }
        } catch { }
    }

    $FromMirrors = Fetch-ServersFromMirrors
    if ($FromMirrors.Count -gt 5) {
        [System.IO.File]::WriteAllText($SnapshotFile, ($FromMirrors | ConvertTo-Json -Depth 2), $Utf8NoBom)
        return ,$FromMirrors
    }

    return ,$Unique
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
        Write-Host (T "OpenPluginPrompt") -ForegroundColor Yellow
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

    Write-Host (T "CountriesHeader") -ForegroundColor Cyan
    Write-Host (T "AllForeignCountries" $script:Servers.Count)
    Write-Host (T "FavoriteCountries" ($FavoriteCountries -join ', ')) -ForegroundColor Magenta
    $Map = @{}; $Idx = 1
    foreach ($G in $Groups) {
        Write-Host "  [$Idx] $($G.Name) — $($G.Count)"
        $Map[$Idx] = $G.Name; $Idx++
    }

    $ChangeRequested = $ForcePrompt
    if (-not $ForcePrompt) {
        try {
            while ([Console]::KeyAvailable) { [Console]::ReadKey($true) | Out-Null }
            Write-Host (T "CountryPromptWait" $LastCountry) -ForegroundColor Gray
            $Deadline = (Get-Date).AddSeconds(4)
            while ((Get-Date) -lt $Deadline) {
                if ([Console]::KeyAvailable) { [Console]::ReadKey($true) | Out-Null; $ChangeRequested = $true; break }
                Start-Sleep -Milliseconds 100
            }
        } catch { }
    }

    $script:SelName = $LastCountry
    if ($ChangeRequested) {
        $Choice = (Read-Host (T "CountryInputPrompt")).Trim()
        if ($Choice -eq "F" -or $Choice -eq "f") {
            $script:SelName = "Favorites"
        } elseif ($Choice -match "^\d+$" -and [int]$Choice -gt 0 -and $Map.ContainsKey([int]$Choice)) {
            $script:SelName = $Map[[int]$Choice]
        } else {
            $script:SelName = "All"
        }
        [System.IO.File]::WriteAllText($ConfigCountryFile, $script:SelName, $Utf8NoBom)
    }
    Write-Host (T "ActiveFilter" $script:SelName) -ForegroundColor Green
}

function Show-SettingsGui {
    $Form = New-Object System.Windows.Forms.Form
    $Form.Text = (T "GuiTitle")
    $Form.Size = New-Object System.Drawing.Size(470, 595)
    $Form.StartPosition = "CenterScreen"
    $Form.FormBorderStyle = "FixedDialog"
    $Form.MaximizeBox = $false
    $Form.TopMost = $true

    $FontNorm = New-Object System.Drawing.Font("Segoe UI", 9)
    $Form.Font = $FontNorm

    $LblLang = New-Object System.Windows.Forms.Label
    $LblLang.Text = (T "GuiLangLabel")
    $LblLang.Location = New-Object System.Drawing.Point(20, 17)
    $LblLang.Size = New-Object System.Drawing.Size(210, 20)
    $Form.Controls.Add($LblLang)

    $CmbLang = New-Object System.Windows.Forms.ComboBox
    $CmbLang.DropDownStyle = "DropDownList"
    $CmbLang.Location = New-Object System.Drawing.Point(240, 14)
    $CmbLang.Size = New-Object System.Drawing.Size(190, 23)
    $CmbLang.Items.AddRange(@((T "GuiLangAuto"), "English (EN)", "Русский (RU)"))
    $CmbLang.SelectedIndex = switch ($script:Language) {
        "EN" { 1 }
        "RU" { 2 }
        default { 0 }
    }
    $Form.Controls.Add($CmbLang)

    $ChkWatchdog = New-Object System.Windows.Forms.CheckBox
    $ChkWatchdog.Text = (T "GuiChkWatchdog")
    $ChkWatchdog.Location = New-Object System.Drawing.Point(20, 47)
    $ChkWatchdog.Size = New-Object System.Drawing.Size(410, 22)
    $ChkWatchdog.Checked = $EnableWatchdog
    $Form.Controls.Add($ChkWatchdog)

    $ChkTray = New-Object System.Windows.Forms.CheckBox
    $ChkTray.Text = (T "GuiChkTray")
    $ChkTray.Location = New-Object System.Drawing.Point(20, 74)
    $ChkTray.Size = New-Object System.Drawing.Size(410, 22)
    $ChkTray.Checked = $MinimizeToTray
    $Form.Controls.Add($ChkTray)

    $ChkSplit = New-Object System.Windows.Forms.CheckBox
    $ChkSplit.Text = (T "GuiChkSplit")
    $ChkSplit.Location = New-Object System.Drawing.Point(20, 101)
    $ChkSplit.Size = New-Object System.Drawing.Size(410, 22)
    $ChkSplit.Checked = $EnableSplitTunneling
    $Form.Controls.Add($ChkSplit)

    $ChkKill = New-Object System.Windows.Forms.CheckBox
    $ChkKill.Text = (T "GuiChkKill")
    $ChkKill.Location = New-Object System.Drawing.Point(20, 128)
    $ChkKill.Size = New-Object System.Drawing.Size(410, 22)
    $ChkKill.Checked = $EnableKillSwitch
    $Form.Controls.Add($ChkKill)

    $ChkDpi = New-Object System.Windows.Forms.CheckBox
    $ChkDpi.Text = (T "GuiChkDpi")
    $ChkDpi.Location = New-Object System.Drawing.Point(20, 155)
    $ChkDpi.Size = New-Object System.Drawing.Size(410, 22)
    $ChkDpi.Checked = $EnableDpiMasking
    $Form.Controls.Add($ChkDpi)

    $ChkMirrors = New-Object System.Windows.Forms.CheckBox
    $ChkMirrors.Text = (T "GuiChkMirrors")
    $ChkMirrors.Location = New-Object System.Drawing.Point(20, 182)
    $ChkMirrors.Size = New-Object System.Drawing.Size(410, 22)
    $ChkMirrors.Checked = $EnableMirrorFallback
    $Form.Controls.Add($ChkMirrors)

    $ChkSound = New-Object System.Windows.Forms.CheckBox
    $ChkSound.Text = (T "GuiChkSound")
    $ChkSound.Location = New-Object System.Drawing.Point(20, 209)
    $ChkSound.Size = New-Object System.Drawing.Size(410, 22)
    $ChkSound.Checked = $EnableSoundAlerts
    $Form.Controls.Add($ChkSound)

    $LblSpeed = New-Object System.Windows.Forms.Label
    $LblSpeed.Text = (T "GuiLblSpeed")
    $LblSpeed.Location = New-Object System.Drawing.Point(20, 244)
    $LblSpeed.Size = New-Object System.Drawing.Size(160, 20)
    $Form.Controls.Add($LblSpeed)

    $TxtSpeed = New-Object System.Windows.Forms.TextBox
    $TxtSpeed.Text = [string]$MinSpeedMbps
    $TxtSpeed.Location = New-Object System.Drawing.Point(185, 241)
    $TxtSpeed.Size = New-Object System.Drawing.Size(60, 23)
    $Form.Controls.Add($TxtSpeed)

    $LblRace = New-Object System.Windows.Forms.Label
    $LblRace.Text = (T "GuiLblRace")
    $LblRace.Location = New-Object System.Drawing.Point(265, 244)
    $LblRace.Size = New-Object System.Drawing.Size(115, 20)
    $Form.Controls.Add($LblRace)

    $TxtRace = New-Object System.Windows.Forms.TextBox
    $TxtRace.Text = [string]$RaceConcurrency
    $TxtRace.Location = New-Object System.Drawing.Point(385, 241)
    $TxtRace.Size = New-Object System.Drawing.Size(45, 23)
    $Form.Controls.Add($TxtRace)

    $LblFav = New-Object System.Windows.Forms.Label
    $LblFav.Text = (T "GuiLblFav")
    $LblFav.Location = New-Object System.Drawing.Point(20, 277)
    $LblFav.Size = New-Object System.Drawing.Size(410, 18)
    $Form.Controls.Add($LblFav)

    $TxtFav = New-Object System.Windows.Forms.TextBox
    $TxtFav.Text = ($FavoriteCountries -join ", ")
    $TxtFav.Location = New-Object System.Drawing.Point(20, 297)
    $TxtFav.Size = New-Object System.Drawing.Size(410, 23)
    $Form.Controls.Add($TxtFav)

    $LblDom = New-Object System.Windows.Forms.Label
    $LblDom.Text = (T "GuiLblDom")
    $LblDom.Location = New-Object System.Drawing.Point(20, 330)
    $LblDom.Size = New-Object System.Drawing.Size(410, 18)
    $Form.Controls.Add($LblDom)

    $TxtDomains = New-Object System.Windows.Forms.TextBox
    $TxtDomains.Multiline = $true
    $TxtDomains.ScrollBars = "Vertical"
    $TxtDomains.Location = New-Object System.Drawing.Point(20, 350)
    $TxtDomains.Size = New-Object System.Drawing.Size(410, 145)
    if (Test-Path $BypassDomainsFile) {
        $TxtDomains.Text = [System.IO.File]::ReadAllText($BypassDomainsFile, $Utf8NoBom)
    }
    $Form.Controls.Add($TxtDomains)

    $BtnSave = New-Object System.Windows.Forms.Button
    $BtnSave.Text = (T "GuiBtnSave")
    $BtnSave.Location = New-Object System.Drawing.Point(160, 510)
    $BtnSave.Size = New-Object System.Drawing.Size(175, 32)
    $BtnSave.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $BtnSave.ForeColor = [System.Drawing.Color]::White
    $BtnSave.FlatStyle = "Flat"

    $BtnCancel = New-Object System.Windows.Forms.Button
    $BtnCancel.Text = (T "GuiBtnCancel")
    $BtnCancel.Location = New-Object System.Drawing.Point(345, 510)
    $BtnCancel.Size = New-Object System.Drawing.Size(85, 32)

    $BtnSave.Add_Click({
        $ParsedSpeed = 0.5
        [double]::TryParse(($TxtSpeed.Text -replace ",", "."), [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$ParsedSpeed) | Out-Null
        $ParsedRace = 3
        [int]::TryParse($TxtRace.Text, [ref]$ParsedRace) | Out-Null
        if ($ParsedRace -lt 1) { $ParsedRace = 1 }; if ($ParsedRace -gt 5) { $ParsedRace = 5 }

        $FavArr = @($TxtFav.Text -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
        $SelectedLang = switch ($CmbLang.SelectedIndex) {
            1 { "EN" }
            2 { "RU" }
            default { "Auto" }
        }

        $NewCfg = [ordered]@{
            Language              = $SelectedLang
            AccountName           = $AccountName
            SoftEtherDir          = $SoftEtherDir
            NicName               = $NicName
            EnableWatchdog        = $ChkWatchdog.Checked
            WatchdogInterval      = $WatchdogInterval
            SpeedCheckIntervalMin = $SpeedCheckIntervalMin
            MinSpeedMbps          = $ParsedSpeed
            ScanTimeoutMs         = $ScanTimeoutMs
            EnableSoundAlerts     = $ChkSound.Checked
            EnableTlsFilter       = $EnableTlsFilter
            EnableDpiMasking      = $ChkDpi.Checked
            RaceConcurrency       = $ParsedRace
            RandomizeMac          = $ChkDpi.Checked
            CustomDns             = $CustomDns
            FavoriteCountries     = $FavArr
            EnableKillSwitch      = $ChkKill.Checked
            EnableSplitTunneling  = $ChkSplit.Checked
            EnableMirrorFallback  = $ChkMirrors.Checked
            MinimizeToTray        = $ChkTray.Checked
        }
        [System.IO.File]::WriteAllText($ConfigFile, ($NewCfg | ConvertTo-Json -Depth 3), $Utf8NoBom)

        $DomLines = @($TxtDomains.Text -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
        [System.IO.File]::WriteAllLines($BypassDomainsFile, [string[]]$DomLines, $Utf8NoBom)

        Load-AppConfig
        Update-TrayMenuTexts
        Apply-SplitTunneling
        Show-TrayBalloon (T "BalloonSavedTitle") (T "BalloonSavedText") $false
        $Form.Close()
    })
    $BtnCancel.Add_Click({ $Form.Close() })

    $Form.Controls.Add($BtnSave)
    $Form.Controls.Add($BtnCancel)
    $Form.ShowDialog() | Out-Null
}
Select-TargetCountry $false

$script:IconYellow = [MemReader]::CreateStatusIcon([System.Drawing.Color]::Gold)
$script:IconGreen  = [MemReader]::CreateStatusIcon([System.Drawing.Color]::LimeGreen)
$script:IconRed    = [MemReader]::CreateStatusIcon([System.Drawing.Color]::Crimson)

$script:TrayIcon = New-Object System.Windows.Forms.NotifyIcon
$script:TrayIcon.Icon = $script:IconYellow
$script:TrayIcon.Text = (T "TrayTooltipSearch")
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

$TrayMenu     = New-Object System.Windows.Forms.ContextMenu
$MenuShow     = $TrayMenu.MenuItems.Add((T "TrayShowHide"))
$MenuStats    = $TrayMenu.MenuItems.Add((T "TrayStats"))
$MenuSettings = $TrayMenu.MenuItems.Add((T "TraySettings"))
$MenuHelp     = $TrayMenu.MenuItems.Add((T "TrayHelp"))
$TrayMenu.MenuItems.Add("-") | Out-Null
$MenuStop     = $TrayMenu.MenuItems.Add((T "TrayStop"))
$MenuNext     = $TrayMenu.MenuItems.Add((T "TrayNext"))
$MenuDeep     = $TrayMenu.MenuItems.Add((T "TrayDeep"))
$MenuCountry  = $TrayMenu.MenuItems.Add((T "TrayCountry"))
$TrayMenu.MenuItems.Add("-") | Out-Null
$MenuAuto     = $TrayMenu.MenuItems.Add((T "TrayAutostart"))
$TrayMenu.MenuItems.Add("-") | Out-Null
$MenuExit     = $TrayMenu.MenuItems.Add((T "TrayExit"))
$script:TrayIcon.ContextMenu = $TrayMenu

function Update-TrayMenuTexts {
    $MenuShow.Text     = (T "TrayShowHide")
    $MenuStats.Text    = (T "TrayStats")
    $MenuSettings.Text = (T "TraySettings")
    $MenuHelp.Text     = (T "TrayHelp")
    $MenuStop.Text     = if ($script:IsPaused) { (T "TrayResume") } else { (T "TrayStop") }
    $MenuNext.Text     = (T "TrayNext")
    $MenuDeep.Text     = (T "TrayDeep")
    $MenuCountry.Text  = (T "TrayCountry")
    $MenuAuto.Text     = (T "TrayAutostart")
    $MenuExit.Text     = (T "TrayExit")
}

function Show-HelpGui {
    $HelpForm = New-Object System.Windows.Forms.Form
    $HelpForm.Text = (T "HelpTitle")
    $HelpForm.Size = New-Object System.Drawing.Size(490, 440)
    $HelpForm.StartPosition = "CenterScreen"
    $HelpForm.FormBorderStyle = "FixedDialog"
    $HelpForm.MaximizeBox = $false
    $HelpForm.TopMost = $true
    $HelpForm.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)

    $TxtHelp = New-Object System.Windows.Forms.TextBox
    $TxtHelp.Multiline = $true
    $TxtHelp.ReadOnly = $true
    $TxtHelp.ScrollBars = "Vertical"
    $TxtHelp.BackColor = [System.Drawing.Color]::White
    $TxtHelp.Location = New-Object System.Drawing.Point(16, 15)
    $TxtHelp.Size = New-Object System.Drawing.Size(442, 335)
    $TxtHelp.Text = (T "HelpText")
    $TxtHelp.SelectionStart = 0
    $TxtHelp.SelectionLength = 0
    $HelpForm.Controls.Add($TxtHelp)

    $BtnClose = New-Object System.Windows.Forms.Button
    $BtnClose.Text = (T "HelpBtnClose")
    $BtnClose.Location = New-Object System.Drawing.Point(180, 360)
    $BtnClose.Size = New-Object System.Drawing.Size(120, 32)
    $BtnClose.Add_Click({ $HelpForm.Close() })
    $HelpForm.Controls.Add($BtnClose)

    $HelpForm.ShowDialog() | Out-Null
}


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
$MenuSettings.Add_Click({ Show-SettingsGui })
$MenuNext.Add_Click({ $script:TrayAction = "N"; $script:AbortToMenu = $true })
$MenuDeep.Add_Click({ $script:TrayAction = "P"; $script:AbortToMenu = $true })
$MenuCountry.Add_Click({ $script:TrayAction = "C"; $script:AbortToMenu = $true })
$MenuAuto.Add_Click({ Toggle-WindowsAutostart })
$MenuExit.Add_Click({ $script:TrayAction = "EXIT"; $script:AbortToMenu = $true })
$MenuHelp.Add_Click({ Show-HelpGui })
$MenuStop.Add_Click({ $script:TrayAction = "STOP"; $script:AbortToMenu = $true })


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
        Show-TrayBalloon (T "AutostartOffTitle") (T "AutostartOffText") $false
        Write-Host (T "AutostartOffLog") -ForegroundColor Yellow
    } else {
        $ScriptPath = Join-Path $PSScriptRoot "AutoConnect.ps1"
        $Cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" -Silent"
        schtasks /Create /TN $TaskName /TR $Cmd /SC ONLOGON /RL HIGHEST /F | Out-Null
        Show-TrayBalloon (T "AutostartOnTitle") (T "AutostartOnText") $false
        Write-Host (T "AutostartOnLog") -ForegroundColor Green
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

        $PhysDns = (Get-DnsClientServerAddress -InterfaceIndex $IfIdx -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses | Select-Object -First 1

        $RoutesToAdd = New-Object System.Collections.Generic.List[string]

        $BaseSubnets = @(
            "5.255.192.0/18", "77.88.0.0/18", "87.250.224.0/19", "93.158.128.0/18", "213.180.192.0/19",
            "87.240.128.0/18", "95.213.0.0/18", "185.32.187.0/24", "195.208.0.0/16", "212.193.0.0/16"
        )
        foreach ($S in $BaseSubnets) { $RoutesToAdd.Add($S) }

        if (Test-Path $BypassRoutesFile) {
            $CustomNets = @([System.IO.File]::ReadAllLines($BypassRoutesFile, $Utf8NoBom) | Where-Object { $_.Trim() -match "^\d+\.\d+\.\d+\.\d+/\d+$" })
            foreach ($C in $CustomNets) { $RoutesToAdd.Add($C.Trim()) }
        }

        $DomainCount = 0
        if (Test-Path $BypassDomainsFile) {
            $Domains = @([System.IO.File]::ReadAllLines($BypassDomainsFile, $Utf8NoBom) | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" -and (-not $_.StartsWith("#")) })
            foreach ($Dom in $Domains) {
                try {
                    $DnsRes = if ($PhysDns) {
                        Resolve-DnsName -Name $Dom -Type A -Server $PhysDns -DnsOnly -ErrorAction SilentlyContinue
                    } else {
                        Resolve-DnsName -Name $Dom -Type A -DnsOnly -ErrorAction SilentlyContinue
                    }
                    $Ips = @($DnsRes | Where-Object { $_.IPAddress } | ForEach-Object { $_.IPAddress })
                    if ($Ips.Count -gt 0) {
                        $DomainCount++
                        foreach ($Ip in $Ips) {
                            $Octets = $Ip -split "\."
                            if ($Octets.Count -eq 4) {
                                $RoutesToAdd.Add("$($Octets[0]).$($Octets[1]).$($Octets[2]).0/24")
                            }
                        }
                    }
                } catch { }
            }
        }

        $UniqueRoutes = @($RoutesToAdd | Select-Object -Unique)
        foreach ($Net in $UniqueRoutes) {
            route delete $Net 2>$null | Out-Null
            route add $Net $Gw metric 5 if $IfIdx 2>$null | Out-Null
        }
        $script:AppliedRoutes = $UniqueRoutes
        Write-Host (T "SplitApplied" $UniqueRoutes.Count $DomainCount $Gw) -ForegroundColor DarkCyan
    } catch { }
}

function Set-KillSwitch([bool]$Block) {
    if (-not $EnableKillSwitch) { return }
	$script:KillSwitchActive = $Block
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
            Write-Host (T "KillSwitchBlocked") -ForegroundColor Red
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
            if ($Key -eq "X") {
                $script:TrayAction = "STOP"
                $script:AbortToMenu = $true
                return $true
            }
            if ($Key -eq "H") {
                Show-HelpGui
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
    try {
        $Adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" -and ($_.InterfaceDescription -match "VPN Client" -or $_.Name -match [regex]::Escape($NicName)) } | Select-Object -First 1
        if ($Adapter) {
            Set-NetIPInterface -InterfaceIndex $Adapter.ifIndex -InterfaceMetric 1 -ErrorAction SilentlyContinue
            if ($CustomDns -and $CustomDns.Count -gt 0) {
                Set-DnsClientServerAddress -InterfaceIndex $Adapter.ifIndex -ServerAddresses $CustomDns -ErrorAction SilentlyContinue
            }
        }
    } catch { }
}


function Get-FormattedBytes([long]$Bytes) {
    if ($Bytes -ge 1GB) { return (T "UnitGB" ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return (T "UnitMB" ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return (T "UnitKB" ($Bytes / 1KB)) }
    return (T "UnitB" $Bytes)
}


function Get-VpnTrafficStats {
    $RxBytes = 0L; $TxBytes = 0L
    $CheckAcc = if ($script:ActiveAccount) { $script:ActiveAccount } else { $AccountName }
    try {
        $Lines = & $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $CheckAcc 2>$null
        foreach ($Line in $Lines) {
            if ($Line -match "(?:Incoming Data Size|Размер входящих данных)\s*\|\s*([\d,\.\s]+)") {
                $CleanNum = ($Matches[1] -replace "[^\d]", "")
                if ($CleanNum -ne "") { $RxBytes = [long]$CleanNum }
            }
            elseif ($Line -match "(?:Outgoing Data Size|Размер исходящих данных)\s*\|\s*([\d,\.\s]+)") {
                $CleanNum = ($Matches[1] -replace "[^\d]", "")
                if ($CleanNum -ne "") { $TxBytes = [long]$CleanNum }
            }
        }
    } catch { }

    if ($RxBytes -eq 0 -and $TxBytes -eq 0) {
        try {
            $Adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" -and ($_.InterfaceDescription -match "VPN Client" -or $_.Name -match [regex]::Escape($NicName)) } | Select-Object -First 1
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
    }
    return @{ Rx = $RxBytes; Tx = $TxBytes }
}

function Show-SessionStats {
    $Uptime = if ($script:IsPaused -or $script:CurrentEndpoint -eq "") { [TimeSpan]::Zero } else { (Get-Date) - $script:ConnectedAt }
    $UptimeStr = (T "UptimeFormat" ([int]$Uptime.TotalHours) $Uptime.Minutes $Uptime.Seconds)

    $Traffic = Get-VpnTrafficStats
    $RxStr = Get-FormattedBytes $Traffic.Rx
    $TxStr = Get-FormattedBytes $Traffic.Tx
    $EpLabel = if ($script:CurrentEndpoint -ne "") { $script:CurrentEndpoint } else { "—" }

    $Msg = (T "StatsBody" $EpLabel $script:SelName $UptimeStr $RxStr $TxStr)
    Write-Host (T "StatsLogHeader" $Msg) -ForegroundColor Cyan
    Show-TrayBalloon (T "StatsBalloonTitle") $Msg $false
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
    Write-Host (T "CheckingSpeed") -ForegroundColor Cyan
    Start-Sleep -Milliseconds 700
    if (Test-AbortToMenu) { return $false }
    try {
        $GeoUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9pcHdoby5pcy8="))
        $SpeedUrl = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cHM6Ly9zcGVlZC5jbG91ZGZsYXJlLmNvbS9fX2Rvd24/Ynl0ZXM9NTAwMDAw"))

        $Info = Invoke-RestMethod -Uri $GeoUrl -TimeoutSec 6
        $ExtIp = $Info.ip
		if ($script:RealHomeIp -ne "" -and $ExtIp.Trim() -eq $script:RealHomeIp) {
            Write-Host (T "TunnelNoTraffic") -ForegroundColor Yellow
            return $false
        }

        $ExtLoc = "$($Info.country), $($Info.city)"

        $Sw = [System.Diagnostics.Stopwatch]::StartNew()
        $Data = Invoke-WebRequest -Uri $SpeedUrl -UseBasicParsing -TimeoutSec 8
        $Sw.Stop()

        $Bytes = $Data.RawContentLength
        if ($Bytes -le 0) { $Bytes = 500000 }
        $Mbps = [Math]::Round((($Bytes * 8) / 1000000) / $Sw.Elapsed.TotalSeconds, 2)

        Write-Host (T "ExternalIpSpeed" $ExtIp $ExtLoc $Mbps) -ForegroundColor Green
        if ($Mbps -lt $MinSpeedMbps) {
            Write-Host (T "SpeedBelowThreshold" $MinSpeedMbps) -ForegroundColor Yellow
            return $false
        }
        $script:LastSpeedMbps = $Mbps
        $script:LastConnSummary = "$ExtLoc | $ExtIp | $Mbps $(T 'SpeedUnit')"
        return $true
    } catch {
        Write-Host (T "TunnelNoTraffic") -ForegroundColor Yellow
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
        Write-Host (T "RaceTrying" ($i + 1) $Count $Ep $CName) -ForegroundColor White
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

            Write-Host (T "ConnectedOk" $WinEp $WinCountry $WinAcc) -ForegroundColor Green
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
    Set-TrayStatus "SCAN" (T "TraySearching")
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
    $TlsTag = if ($EnableTlsFilter) { (T "TlsFilterTag") } else { "TCP" }
    $ModeText = if ($script:DeepPortScan) { (T "DeepScanMode" $Ports.Count $TlsTag) } else { (T "FastScanMode" $Ports.Count $TlsTag) }

    Write-Host (T "ScanProgress" $ModeText $PoolIps.Count $script:SelName) -ForegroundColor Cyan
    $OpenEndpoints = @([MemReader]::FastScanPorts($PoolIps, $Ports, $ScanTimeoutMs, $EnableTlsFilter))
    $script:DeepPortScan = $false
    if ($script:AbortToMenu -or (Test-AbortToMenu)) { return $false }

    if ($OpenEndpoints.Count -eq 0) {
        Write-Host (T "NoOpenPorts") -ForegroundColor Yellow
        if (-not $script:LastRefreshTime -or ((Get-Date) - $script:LastRefreshTime).TotalSeconds -ge 30) {
            if ([MemReader]::ClickRefreshButton($Proc.Id)) {
                $script:LastRefreshTime = Get-Date
                Write-Host (T "RefreshClicked") -ForegroundColor Cyan
                for ($w = 1; $w -le 8; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
            } else {
                Write-Host (T "PluginClosedHint") -ForegroundColor Yellow
                for ($w = 1; $w -le 5; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
            }
        } else {
            Write-Host (T "WaitingPluginReload") -ForegroundColor Gray
            for ($w = 1; $w -le 5; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
        }
        return $false
    }

    $PortStats = $OpenEndpoints | ForEach-Object {
        $EpOnly = ($_ -split "\|")[0]
        ($EpOnly -split ":")[1]
    } | Group-Object | Sort-Object Count -Descending | ForEach-Object { (T "PortCountItem" $_.Name $_.Count) }

    Write-Host (T "OpenPortsFound" $OpenEndpoints.Count) -ForegroundColor Green
    Write-Host (T "WorkingPorts" ($PortStats -join ', ')) -ForegroundColor Cyan
    Write-Host (T "Top10Nodes") -ForegroundColor Gray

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
            Write-Host (T "PoolExhausted") -ForegroundColor Yellow
            for ($w = 1; $w -le 8; $w++) { if (Test-AbortToMenu) { return $false }; Start-Sleep -Seconds 1 }
        }
    }
    return $false
}
$script:CurrentEndpoint = ""
$script:ActiveAccount   = ""
$script:LastConnSummary = ""
$script:LastSpeedMbps   = 0.0
$script:ConnectedAt     = Get-Date
$script:LastSpeedCheck  = Get-Date
$script:LastSnapshotSync = Get-Date
$script:BaseRxBytes     = 0L
$script:BaseTxBytes     = 0L
$script:AbortToMenu     = $false
$script:DeepPortScan    = $false
$script:IsPaused        = $false

function Invoke-VpnStop {
    $script:IsPaused = $true
    Set-KillSwitch $false
    if ($script:ActiveAccount) {
        & $VpnCmdPath /CLIENT localhost /CMD AccountDisconnect $script:ActiveAccount 2>$null | Out-Null
    }
    & $VpnCmdPath /CLIENT localhost /CMD AccountDisconnect $AccountName 2>$null | Out-Null
    Cleanup-RaceAccounts 5 ""
    $script:CurrentEndpoint = ""
    Set-TrayStatus "ERR" (T "TrayPaused")
    Update-TrayMenuTexts
    Show-TrayBalloon (T "BalloonPausedTitle") (T "BalloonPausedText") $false
    Write-Host (T "PausedLog") -ForegroundColor Yellow
}

try {
    while ($true) {
        if ($script:IsPaused) {
            [System.Windows.Forms.Application]::DoEvents()
            if ($script:TrayAction -eq "EXIT") { throw "UserExit" }
            if ($script:TrayAction -eq "STOP") {
                $script:TrayAction = ""
                $script:IsPaused = $false
                Update-TrayMenuTexts
                Write-Host (T "ResumedLog") -ForegroundColor Green
                continue
            }
            if ($script:TrayAction -eq "C") {
                $script:TrayAction = ""
                Select-TargetCountry $true
                $script:IsPaused = $false
                Update-TrayMenuTexts
                continue
            }
            try {
                if ([Console]::KeyAvailable) {
                    $K = [Console]::ReadKey($true).Key
                    if ($K -eq "X") {
                        $script:IsPaused = $false
                        Update-TrayMenuTexts
                        Write-Host (T "ResumedLog") -ForegroundColor Green
                        continue
                    } elseif ($K -eq "H") {
                        Show-HelpGui
                    } elseif ($K -eq "C") {
                        Select-TargetCountry $true
                        $script:IsPaused = $false
                        Update-TrayMenuTexts
                        continue
                    }
                }
            } catch { }
            Start-Sleep -Milliseconds 150
            continue
        }

        while (-not (Connect-BestVpn)) {
            if ($script:TrayAction -eq "EXIT") { throw "UserExit" }
            if ($script:TrayAction -eq "STOP") {
                $script:TrayAction = ""
                $script:AbortToMenu = $false
                Invoke-VpnStop
                break
            }
            if ($script:AbortToMenu -or $script:TrayAction -eq "C") {
                $script:TrayAction = ""
                Write-Host (T "AbortedToMenu") -ForegroundColor Yellow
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

        if ($script:IsPaused) { continue }

        try {
            $Adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" -and ($_.InterfaceDescription -match "VPN Client" -or $_.Name -match [regex]::Escape($NicName)) } | Select-Object -First 1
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
$TraySummary = if ($script:LastConnSummary) { "VPN: $($script:LastConnSummary)" } else { (T "TrayVpnActive" $script:CurrentEndpoint) }
Set-TrayStatus "OK" $TraySummary
        Update-TrayMenuTexts
        Show-TrayBalloon (T "BalloonVpnConnected") "$($script:LastConnSummary)" $false

        if (-not $EnableWatchdog) { Start-Sleep -Seconds 3; break }

        $FavHint = ""
        for ($f = 0; $f -lt [Math]::Min(9, $FavoriteCountries.Count); $f++) {
            $FavHint += "[$($f + 1)] $($FavoriteCountries[$f]) "
        }

        if ($MinimizeToTray -and $script:ConsoleVisible) {
            Write-Host (T "TrayMinimizedLog") -ForegroundColor DarkCyan
            Start-Sleep -Seconds 2
            $script:ConsoleVisible = $false
            [MemReader]::SetConsoleVisibility($false)
        } else {
            Write-Host (T "WatchdogActiveHint" $WatchdogInterval) -ForegroundColor Cyan
            if ($FavHint -ne "") { Write-Host (T "FavQuickSelectHint" $FavHint) -ForegroundColor DarkGray }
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
                            elseif ($K -eq "X") { $KeyAction = "STOP" }
                            elseif ($K -eq "H") { $KeyAction = "HELP" }
                            elseif ($Ch -match "^[1-9]$") { $KeyAction = "FAV_$Ch" }
                        }
                    } catch { }
                }

                if ($KeyAction -eq "STOP") {
                    Invoke-VpnStop
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "HELP") {
                    Show-HelpGui
                } elseif ($KeyAction -eq "N") {
                    Write-Host (T "CmdNextLog") -ForegroundColor Yellow
                    if ($script:CurrentEndpoint -ne "") {
                        Update-ServerScore $script:CurrentEndpoint -4
                        Remove-GoodServer $script:CurrentEndpoint
                        Add-BadIp (($script:CurrentEndpoint -split ":")[0])
                    }
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "P") {
                    Write-Host (T "CmdDeepLog") -ForegroundColor Magenta
                    $script:DeepPortScan = $true
                    $ForceSwitch = $true; break
                } elseif ($KeyAction -eq "C") {
                    Write-Host (T "CmdCountryLog") -ForegroundColor Yellow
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
                    Write-Host (T "CmdResetLog") -ForegroundColor Green
                } elseif ($KeyAction -match "^FAV_([1-9])$") {
                    $FavIdx = [int]$Matches[1] - 1
                    if ($FavIdx -lt $FavoriteCountries.Count) {
                        $script:SelName = $FavoriteCountries[$FavIdx]
                        [System.IO.File]::WriteAllText($ConfigCountryFile, $script:SelName, $Utf8NoBom)
                        Write-Host (T "QuickFavLog" $script:SelName) -ForegroundColor Green
                        Show-TrayBalloon (T "BalloonCountryTitle") (T "BalloonCountryText" $script:SelName) $false
                        $ForceSwitch = $true; break
                    }
                }
                Start-Sleep -Milliseconds 150
            }

            if ($script:IsPaused) { break }

            if (-not $ForceSwitch) {
                $CheckAcc = if ($script:ActiveAccount) { $script:ActiveAccount } else { $AccountName }
                $St = (& $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $CheckAcc) -join "`n"
                $TcpCheck = @([MemReader]::FastScanPorts([string[]]@("1.1.1.1"), [int[]]@(443), 1500, $false))
                $NetOk = ($TcpCheck.Count -gt 0)
                if (($St -notmatch "Connection Completed|Подключено|Сеанс установлен") -or (-not $NetOk)) {
                    Play-Alert "ERR"
                    Set-TrayStatus "ERR" (T "TrayConnLost")
                    Set-KillSwitch $true
                    if ($script:CurrentEndpoint -ne "") { Update-ServerScore $script:CurrentEndpoint -6 }
                    Show-TrayBalloon (T "BalloonLostTitle") (T "BalloonLostText") $true
                    Write-Host (T "WatchdogLostLog") -ForegroundColor Red
                    $ForceSwitch = $true
                } else {
                    if ($script:CurrentEndpoint -ne "") { Update-ServerScore $script:CurrentEndpoint 0.5 }

                    if (((Get-Date) - $script:LastSpeedCheck).TotalMinutes -ge $SpeedCheckIntervalMin) {
                        $script:LastSpeedCheck = Get-Date
                        $CurMbps = Test-BackgroundSpeed
                        if ($CurMbps -gt 0 -and $CurMbps -lt $MinSpeedMbps) {
                            Play-Alert "ERR"
                            Update-ServerScore $script:CurrentEndpoint -3
                            Show-TrayBalloon (T "BalloonSlowTitle" $CurMbps) (T "BalloonSlowText") $true
                            Write-Host (T "WatchdogSlowLog" $CurMbps $MinSpeedMbps) -ForegroundColor Yellow
                            $ForceSwitch = $true
                        }
                    }

                    if (((Get-Date) - $script:LastSnapshotSync).TotalMinutes -ge 150) {
                        $script:LastSnapshotSync = Get-Date
                        $null = Get-FreshServers
                    }
                }
            }

            if ($ForceSwitch) { break }
        }
    }
} catch {
    if ($_.Exception.Message -ne "UserExit") {
        [MemReader]::SetConsoleVisibility($true)
        Write-Host (T "CriticalError" $_.Exception.Message) -ForegroundColor Red
        Start-Sleep -Seconds 5
    }
} finally {
    Set-KillSwitch $false
    if ($script:AppliedRoutes) {
        foreach ($Net in $script:AppliedRoutes) {
            route delete $Net 2>$null | Out-Null
        }
    }
    if ($script:TrayIcon) {
        $script:TrayIcon.Visible = $false
        $script:TrayIcon.Dispose()
    }
}
