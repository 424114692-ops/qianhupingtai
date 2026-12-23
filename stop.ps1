param([int]$Port = 3211)
$ErrorActionPreference = 'Stop'
try { $platformHealth = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/health" -TimeoutSec 2 }
catch { Write-Host '该端口没有正在运行的千湖守望服务。'; exit 0 }
if ($platformHealth.project -ne 'qianhu-shouwang') { throw '该端口属于其他程序，未停止任何进程。' }
$platformEntry = (Join-Path $PSScriptRoot 'server\index.mjs').Replace('/', '\')
$managedEntry = (Join-Path $PSScriptRoot 'scripts\ensure-subsystems.mjs').Replace('/', '\')
foreach ($connection in (Get-NetTCPConnection -LocalPort $Port -State Listen)) {
    $platformProcess = Get-CimInstance Win32_Process -Filter ('ProcessId=' + $connection.OwningProcess)
    $platformCommand = [string]$platformProcess.CommandLine
    $normalized = $platformCommand.Replace('/', '\')
    $managed = $normalized.Contains($managedEntry) -and $normalized.Contains('--start-hub')
    if ($platformProcess.Name -eq 'node.exe' -and ($normalized.Contains($platformEntry) -or $managed)) {
        Stop-Process -Id $platformProcess.ProcessId
        Write-Host ('已停止千湖守望，进程：' + $platformProcess.ProcessId)
    } else {
        Write-Host '服务由其他入口启动，请在对应服务窗口按 Ctrl+C 停止。'
    }
}
