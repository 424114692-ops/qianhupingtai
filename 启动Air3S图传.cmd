@echo off
setlocal
cd /d "%~dp0"
echo Air 3S - MediaMTX. Keep this window open. Stop with Ctrl+C.
"air3s-relay\mediamtx.exe" "air3s-relay\mediamtx.yml"
if errorlevel 1 pause
