@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" (
  "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" -B "启动工作台.py"
) else (
  py -3.12 -c "import onnxruntime" >nul 2>nul
  if not errorlevel 1 (
    py -3.12 -B "启动工作台.py"
  ) else if exist "%USERPROFILE%\miniconda3\python.exe" (
    "%USERPROFILE%\miniconda3\python.exe" -B "启动工作台.py"
  ) else (
    where python >nul 2>nul
    if errorlevel 1 (
      py -3 -B "启动工作台.py"
    ) else (
      python -B "启动工作台.py"
    )
  )
)
if errorlevel 1 pause
