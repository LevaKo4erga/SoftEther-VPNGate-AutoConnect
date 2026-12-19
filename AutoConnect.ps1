# --- НАСТРОЙКИ ---
$AccountName = "Auto_VPNGate"
$SoftEtherDir = "C:\Program Files\SoftEther VPN Client"
$NicName = "VPN"
$EnableWatchdog = $true   # $true = следить за связью; $false = закрыть окно после подключения
# -----------------

$VpnCmdPath = Join-Path $SoftEtherDir "vpncmd.exe"
$CsPath = Join-Path $PSScriptRoot "MemReader.cs"
$ConfigCountryFile = Join-Path $PSScriptRoot "last_country.txt"
$BadIpsFile = Join-Path $PSScriptRoot "bad_ips.txt"
$GoodServersFile = Join-Path $PSScriptRoot "good_servers.txt"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $CsPath) -or -not (Test-Path $VpnCmdPath)) {
    Write-Host "Ошибка: проверьте наличие MemReader.cs и vpncmd.exe" -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit
}

Add-Type -Path $CsPath

# 1. Автозапуск SoftEther VPN Client Manager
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

if (-not $Proc) {
    Write-Host "Не удалось запустить SoftEther VPN Client Manager." -ForegroundColor Red
    Start-Sleep -Seconds 5
    exit
}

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
    return @($List | Sort-Object { $_.Country -eq "Other" } | Group-Object IP | ForEach-Object { $_.Group[0] })
}

$Servers = @()
while ($true) {
    $Servers = Get-FreshServers
    if ($Servers.Count -gt 5) { break }
    Write-Host "Откройте окно 'VPN Gate Public VPN Relay Servers' в SoftEther для загрузки списка..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
}

# 2. Выбор страны с автоподстановкой из last_country.txt
$Groups = @($Servers | Where-Object { $_.Country -ne "Other" } | Group-Object Country | Sort-Object Count -Descending)

$LastCountry = "All"
if (Test-Path $ConfigCountryFile) {
    $RawSaved = [System.IO.File]::ReadAllText($ConfigCountryFile, $Utf8NoBom)
    if ($RawSaved) {
        $Cleaned = $RawSaved.Replace([char]0xFEFF, "").Trim()
        if ($Cleaned -ne "") { $LastCountry = $Cleaned }
    }
}

Write-Host "`n=== ДОСТУПНЫЕ СТРАНЫ (кроме РФ) ===" -ForegroundColor Cyan
Write-Host "  [0] Все зарубежные страны ($($Servers.Count))"
$Map = @{}; $Idx = 1
foreach ($G in $Groups) {
    Write-Host "  [$Idx] $($G.Name) — $($G.Count)"
    $Map[$Idx] = $G.Name
    $Idx++
}

$ChangeRequested = $false
try {
    while ([Console]::KeyAvailable) { [Console]::ReadKey($true) | Out-Null }
    Write-Host "`nПрошлый выбор: [$LastCountry]. Нажмите любую клавишу за 4 сек, чтобы сменить..." -ForegroundColor Gray
    $Deadline = (Get-Date).AddSeconds(4)
    while ((Get-Date) -lt $Deadline) {
        if ([Console]::KeyAvailable) {
            [Console]::ReadKey($true) | Out-Null
            $ChangeRequested = $true
            break
        }
        Start-Sleep -Milliseconds 100
    }
} catch { }

$SelName = $LastCountry
if ($ChangeRequested) {
    $Choice = Read-Host "Введите номер страны (0 — все страны)"
    if ($Choice -match "^\d+$" -and [int]$Choice -gt 0 -and $Map.ContainsKey([int]$Choice)) {
        $SelName = $Map[[int]$Choice]
    } else {
        $SelName = "All"
    }
    [System.IO.File]::WriteAllText($ConfigCountryFile, $SelName, $Utf8NoBom)
    Write-Host "Сохранен новый выбор: $SelName" -ForegroundColor DarkCyan
}

# 3. Функции Белого и Черного списков
function Save-GoodServer($Endpoint, $Country) {
    $Entry = "$Endpoint|$Country"
    $Existing = if (Test-Path $GoodServersFile) { @([System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom)) } else { @() }
    $Filtered = @($Existing | Where-Object { $_ -ne $Entry -and $_.Trim() -ne "" })
    $Updated = @($Entry) + $Filtered | Select-Object -First 30
    [System.IO.File]::WriteAllLines($GoodServersFile, [string[]]$Updated, $Utf8NoBom)
}

function Remove-GoodServer($Endpoint) {
    if (Test-Path $GoodServersFile) {
        $Filtered = @([System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom) | Where-Object { $_ -notmatch "^$([regex]::Escape($Endpoint))\|" -and $_.Trim() -ne "" })
        [System.IO.File]::WriteAllLines($GoodServersFile, [string[]]$Filtered, $Utf8NoBom)
    }
}

function Add-BadIp($Ip) {
    $Existing = if (Test-Path $BadIpsFile) { @([System.IO.File]::ReadAllLines($BadIpsFile, $Utf8NoBom)) } else { @() }
    if ($Existing -notcontains $Ip) {
        $Updated = @($Existing + $Ip | Where-Object { $_.Trim() -ne "" })
        [System.IO.File]::WriteAllLines($BadIpsFile, [string[]]$Updated, $Utf8NoBom)
    }
}

function Try-Endpoint($Ep, $CName) {
    Write-Host "  -> Пробуем $Ep [$CName]..." -ForegroundColor White
    & $VpnCmdPath /CLIENT localhost /CMD AccountDisconnect $AccountName | Out-Null
    & $VpnCmdPath /CLIENT localhost /CMD AccountDelete $AccountName | Out-Null
    & $VpnCmdPath /CLIENT localhost /CMD AccountCreate $AccountName /SERVER:$Ep /HUB:VPNGATE /USERNAME:vpn /NICNAME:$NicName | Out-Null
    & $VpnCmdPath /CLIENT localhost /CMD AccountPasswordSet $AccountName /PASSWORD:vpn /TYPE:standard | Out-Null
    & $VpnCmdPath /CLIENT localhost /CMD AccountConnect $AccountName

    for ($sec = 1; $sec -le 5; $sec++) {
        Start-Sleep -Seconds 1
        $St = (& $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $AccountName) -join "`n"
        if ($St -match "Connection Completed|Подключено|Сеанс установлен") {
            Write-Host "`n[OK] ПОДКЛЮЧЕНО к $Ep [$CName]!" -ForegroundColor Green
            Save-GoodServer $Ep $CName
            return $true
        }
    }
    return $false
}

# 4. Поиск и подключение (с обновлением базы из памяти при каждом цикле)
function Connect-BestVpn {
    & $VpnCmdPath /CLIENT localhost /CMD NicCreate $NicName | Out-Null

    $FreshList = Get-FreshServers
    if ($FreshList.Count -gt 5) { $script:Servers = $FreshList }

    $Target = if ($SelName -eq "All") { @($script:Servers) } else { @($script:Servers | Where-Object { $_.Country -eq $SelName }) }
    if ($Target.Count -eq 0) { $Target = @($script:Servers) }

    if ((Test-Path $BadIpsFile) -and ((Get-Item $BadIpsFile).LastWriteTime -lt (Get-Date).AddHours(-4))) {
        Remove-Item $BadIpsFile -Force
    }
    $BadIps = if (Test-Path $BadIpsFile) { @([System.IO.File]::ReadAllLines($BadIpsFile, $Utf8NoBom)) } else { @() }

    # Сначала пробуем избранные серверы из good_servers.txt
    if (Test-Path $GoodServersFile) {
        $SavedLines = @([System.IO.File]::ReadAllLines($GoodServersFile, $Utf8NoBom) | Where-Object { $_.Trim() -ne "" })
        $MatchingSaved = foreach ($Line in $SavedLines) {
            $Parts = $Line -split "\|"
            $Ep = $Parts[0]
            $CName = if ($Parts.Count -gt 1) { $Parts[1] } else { "Unknown" }
            $IpOnly = ($Ep -split ":")[0]
            if (($SelName -eq "All" -or $CName -eq $SelName) -and ($BadIps -notcontains $IpOnly)) {
                [PSCustomObject]@{ Endpoint = $Ep; Country = $CName; IP = $IpOnly }
            }
        }

        if ($MatchingSaved) {
            Write-Host "Проверяем избранные серверы ($(@($MatchingSaved).Count))..." -ForegroundColor Magenta
            foreach ($Item in $MatchingSaved) {
                if (Try-Endpoint $Item.Endpoint $Item.Country) { return $true }
                Remove-GoodServer $Item.Endpoint
                Add-BadIp $Item.IP
            }
        }
    }

    # Многопоточный поиск новых серверов
    $CleanTarget = @($Target | Where-Object { $BadIps -notcontains $_.IP })
    if ($CleanTarget.Count -eq 0) { $CleanTarget = @($Target) }

    $SampleSize = [Math]::Min(100, $CleanTarget.Count)
    $PoolItems = @($CleanTarget | Get-Random -Count $SampleSize)
    [string[]]$PoolIps = @($PoolItems | ForEach-Object { $_.IP })

    $Ports = @(443, 995, 5555, 1194, 992, 1764, 1598, 1376, 1472, 1856, 1730, 1691, 1226)

    Write-Host "Сканируем в 64 потока $($PoolIps.Count) серверов ($SelName)..." -ForegroundColor Cyan
    $OpenEndpoints = @([MemReader]::FastScanPorts($PoolIps, $Ports, 450))

    if ($OpenEndpoints.Count -eq 0) {
        Write-Host "Открытых портов не найдено. Повторяем..." -ForegroundColor Yellow
        return $false
    }

    Write-Host "Найдено открытых портов: $($OpenEndpoints.Count). Подключаемся..." -ForegroundColor Cyan
    foreach ($Ep in ($OpenEndpoints | Select-Object -First 15)) {
        $IpOnly = ($Ep -split ":")[0]
        $SrvObj = $Target | Where-Object { $_.IP -eq $IpOnly } | Select-Object -First 1
        $CName = if ($SrvObj) { $SrvObj.Country } else { "Unknown" }

        if (Try-Endpoint $Ep $CName) { return $true }
        Add-BadIp $IpOnly
    }
    return $false
}

# 5. Запуск и Watchdog (проверка статуса SoftEther + реального интернета 1.1.1.1)
while (-not (Connect-BestVpn)) {
    Write-Host "Не удалось подключиться, новая попытка через 3 сек..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
}
[System.Media.SystemSounds]::Asterisk.Play()

if (-not $EnableWatchdog) {
    Write-Host "Готово! Окно закроется через 3 секунды..." -ForegroundColor Green
    Start-Sleep -Seconds 3
    exit
}

Write-Host "`n[Watchdog] Контроль связи и интернета активен (каждые 15 сек)." -ForegroundColor Cyan
while ($true) {
    Start-Sleep -Seconds 15
    $St = (& $VpnCmdPath /CLIENT localhost /CMD AccountStatusGet $AccountName) -join "`n"
    $NetOk = Test-Connection -ComputerName "1.1.1.1" -Count 1 -Quiet -ErrorAction SilentlyContinue
    if (($St -notmatch "Connection Completed|Подключено|Сеанс установлен") -or (-not $NetOk)) {
        [System.Media.SystemSounds]::Hand.Play()
        Write-Host "`n[Watchdog] Связь потеряна или зависла! Ищем новый сервер..." -ForegroundColor Red
        while (-not (Connect-BestVpn)) { Start-Sleep -Seconds 3 }
        [System.Media.SystemSounds]::Asterisk.Play()
    }
}
