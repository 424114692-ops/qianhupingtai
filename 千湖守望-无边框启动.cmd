@echo off
cd /d "%~dp0"
"runtime\node.exe" launch-gpu.mjs --fullscreen
if errorlevel 1 pause
