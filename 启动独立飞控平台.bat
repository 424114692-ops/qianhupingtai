@echo off
setlocal
cd /d "%~dp0"
python -B subsystems\uav-gcs\server.py --port 8002 --hub http://127.0.0.1:3211 --open
if errorlevel 1 pause
