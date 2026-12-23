@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

set "PORT=8000"
set "HOST=0.0.0.0"
set "VENV_DIR="

if exist "%~dp0backend\.venv\Scripts\python.exe" set "VENV_DIR=%~dp0backend\.venv"
if not defined VENV_DIR if exist "%~dp0.venv\Scripts\python.exe" set "VENV_DIR=%~dp0.venv"
if not defined VENV_DIR if exist "%~dp0venv\Scripts\python.exe" set "VENV_DIR=%~dp0venv"
if not defined VENV_DIR if exist "%~dp0backend\venv\Scripts\python.exe" set "VENV_DIR=%~dp0backend\venv"

if not defined VENV_DIR (
  echo [PRAMAAN] No virtual environment found. Creating backend\.venv ...
  set "PY_CMD="
  where py >nul 2>&1
  if not errorlevel 1 set "PY_CMD=py -3"
  if not defined PY_CMD (
    where python >nul 2>&1
    if not errorlevel 1 set "PY_CMD=python"
  )
  if not defined PY_CMD (
    echo [PRAMAAN] Python was not found. Install Python 3 and try again.
    pause
    exit /b 1
  )
  !PY_CMD! -m venv "%~dp0backend\.venv"
  if errorlevel 1 (
    echo [PRAMAAN] Failed to create the virtual environment.
    pause
    exit /b 1
  )
  set "VENV_DIR=%~dp0backend\.venv"
)

echo [PRAMAAN] Using venv: !VENV_DIR!
call "!VENV_DIR!\Scripts\activate.bat"
if errorlevel 1 (
  echo [PRAMAAN] Failed to activate the virtual environment.
  pause
  exit /b 1
)

cd /d "%~dp0backend"

"!VENV_DIR!\Scripts\python.exe" -c "import uvicorn" >nul 2>&1
if errorlevel 1 goto :install_deps
"!VENV_DIR!\Scripts\python.exe" -c "import app.main" >nul 2>&1
if not errorlevel 1 goto :deps_ok

:install_deps
echo [PRAMAAN] Installing backend dependencies...
"!VENV_DIR!\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 (
  echo [PRAMAAN] pip install failed. Check your internet connection and Python version ^(3.10 - 3.12^).
  pause
  exit /b 1
)

:deps_ok
echo.
echo [PRAMAAN] Starting API + frontend at http://localhost:%PORT%
echo [PRAMAAN] API docs: http://localhost:%PORT%/docs
echo [PRAMAAN] Press Ctrl+C to stop.
echo.

rem Open the browser only after the server has had a few seconds to come up
start "" /b powershell -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Seconds 3; Start-Process 'http://localhost:%PORT%'"
"!VENV_DIR!\Scripts\python.exe" -m uvicorn app.main:app --reload --host %HOST% --port %PORT%

echo.
echo [PRAMAAN] Server stopped ^(exit code %errorlevel%^).
pause
endlocal
