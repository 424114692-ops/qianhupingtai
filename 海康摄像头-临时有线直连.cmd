@echo off
chcp 65001 >nul
echo 千湖守望  ^|  海康有线直连
echo 适用于摄像头与本机的 Realtek 有线网卡接在同一交换机，且交换机没有分配地址的情况。
echo 将申请管理员权限，临时添加仅通往 192.168.1.64 的路由和有线地址。重启后自动失效。
echo 不会更改 Wi-Fi 或默认网关。出现确认窗口时请核对脚本路径。
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\camera-wired.ps1"
set "rc=%errorlevel%"
if "%rc%"=="0" echo 本机专用有线地址和路由已就绪。请在实况监控的设备连接中连接海康，核对画面。
if "%rc%"=="1" echo 配置未完成。请检查是否有地址冲突。日志见 %%TEMP%% 下的 qianhu-camera-link.log
if "%rc%"=="2" echo 未找到已接通的 Realtek 有线网卡，请检查电脑和交换机之间的网线。
if "%rc%"=="3" echo 检测到已有网络配置，已跳过修改。可先直接尝试平台的设备连接。
if "%rc%"=="4" echo 未获管理员授权，未修改网卡。
pause
exit /b %rc%
