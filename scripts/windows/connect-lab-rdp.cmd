@echo off
setlocal
set "SCRIPT_DIR=%~dp0"

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass ^
  -File "%SCRIPT_DIR%connect-lab-rdp.ps1" %*

if errorlevel 1 (
  echo.
  echo Connection helper failed. Review the message above.
  pause
)
