@echo off
setlocal
chcp 65001 >nul
set "ROOT=%~dp0"
if not exist "%ROOT%launch-gpu.mjs" set "ROOT=D:\千湖护童-平台源码\"
set "NODE=node.exe"
if exist "D:\work\node.exe" set "NODE=D:\work\node.exe"
if exist "%ROOT%runtime\node.exe" set "NODE=%ROOT%runtime\node.exe"
"%NODE%" "%ROOT%launch-gpu.mjs" --integrated
if errorlevel 1 (
  echo 请查看上方错误，日志位置 %ROOT%output\launcher
  pause
  exit /b 1
)
exit /b 0
