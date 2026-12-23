$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$NoBrowser = $env:RIVER_NO_BROWSER -eq '1'
if (-not $env:PORT) { $env:PORT = '3211' }
if (-not $env:HOST) { $env:HOST = '0.0.0.0' }
$platformPort = 0
if (-not [int]::TryParse($env:PORT, [ref]$platformPort) -or $platformPort -lt 1 -or $platformPort -gt 65535) { throw 'PORT 必须是 1 到 65535 之间的端口号。' }
$localUrl = "http://127.0.0.1:${platformPort}"
function Show-AccessAddresses {
    Write-Host "本机访问：$localUrl" -ForegroundColor Green
    if ($env:HOST -ne '0.0.0.0') { Write-Host "当前只监听 $env:HOST"; return }
    Write-Host '局域网共享已启用。队友连接本机热点后，打开热点网卡对应的网址：' -ForegroundColor Cyan
    try {
        $lanAddresses = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
            Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' -and $_.AddressState -eq 'Preferred' } |
            Sort-Object @{Expression={ if ($_.InterfaceAlias -match 'VMware|vEthernet|VirtualBox|VPN') { 1 } else { 0 } }}, InterfaceAlias, IPAddress)
        foreach ($item in $lanAddresses) {
            $ip = $item.IPAddress
            $networkHint = if ($item.InterfaceAlias -match 'VMware|vEthernet|VirtualBox|VPN') { '（虚拟网络，通常不用于热点）' } else { '' }
            Write-Host ("  http://${ip}:${platformPort}  [" + $item.InterfaceAlias + "] $networkHint") -ForegroundColor Cyan
        }
        if ($lanAddresses.Count -eq 0) { Write-Host '未发现局域网地址，请先开启移动热点。' -ForegroundColor Yellow }
    } catch { Write-Host '未能读取网卡地址，可在平台右上角“队友访问”中查看。' -ForegroundColor Yellow }
    Write-Host '热点开启后，在平台右上角“队友访问”中点击“刷新地址”，即可复制最新网址。'
    Write-Host '若防火墙弹窗，请允许 Node.js 在热点对应的网络上通信。不要把 127.0.0.1 发给队友。'
}
$platformNode = Join-Path $PSScriptRoot 'runtime\node.exe'
if (-not (Test-Path -LiteralPath $platformNode)) { $platformNode = 'node' }
if ($platformNode -eq 'node' -and -not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host 'Node.js 22.13 or newer is required. Install Node.js LTS, then run again.' -ForegroundColor Yellow
    if (-not $NoBrowser) { Read-Host 'Press Enter to close' }
    exit 1
}
$response = $null
try { $response = Invoke-RestMethod -Uri "$localUrl/api/health" -TimeoutSec 2 } catch { }
    if ($response -and $response.ok -and $response.version -eq '4.0.0' -and $response.project -eq 'qianhu-shouwang') {
        if ($env:HOST -eq '0.0.0.0' -and $response.listeningHost -ne '0.0.0.0') {
            Write-Host 'A local-only instance is running. Close its server window, then launch LAN mode again.'
            if (-not $NoBrowser) { Read-Host 'Press Enter to close' }
            exit 1
        }
        $networkInfo = $null
        try { $networkInfo = Invoke-RestMethod -Uri "$localUrl/api/network" -TimeoutSec 2 } catch { }
        if (-not $networkInfo) {
            $legacyState = $null
            try { $legacyState = Invoke-RestMethod -Uri "$localUrl/api/state" -TimeoutSec 2 } catch { }
            if (-not $legacyState -or $null -eq $legacyState.networkAddresses) {
                Write-Host '当前服务无法提供访问地址。请关闭原服务窗口后重新启动。' -ForegroundColor Yellow
                if (-not $NoBrowser) { Read-Host '按 Enter 关闭此提示窗口' }
                exit 1
            }
            Write-Host '当前后台可继续使用，新页面将兼容读取局域网地址；下次正常重启后显示网卡名称。' -ForegroundColor Cyan
        }
        & $platformNode (Join-Path $PSScriptRoot 'scripts/ensure-subsystems.mjs')
        Show-AccessAddresses
        if (-not $NoBrowser) {
            Start-Process $localUrl
            Read-Host '已打开正在运行的平台，请保持原服务窗口开启。按 Enter 关闭此提示窗口'
        }
        exit 0
    }
if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'dist\index.html'))) {
    Write-Host 'Building the platform for the first time...'
    if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'node_modules'))) {
        & npm.cmd ci --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { if (-not $NoBrowser) { Read-Host 'Install failed. Press Enter to close' }; exit 1 }
    }
    & npm.cmd run build
    if ($LASTEXITCODE -ne 0) { if (-not $NoBrowser) { Read-Host 'Build failed. Press Enter to close' }; exit 1 }
}
# This visible console is intentional: it is the user-launched server and stop control.
Show-AccessAddresses
Write-Host 'Keep this window open while presenting. Press Ctrl+C to stop.'
& $platformNode (Join-Path $PSScriptRoot 'scripts/ensure-subsystems.mjs') --start-hub
if ($LASTEXITCODE -ne 0 -and -not $NoBrowser) { Read-Host 'Server stopped with an error. Press Enter to close' }
