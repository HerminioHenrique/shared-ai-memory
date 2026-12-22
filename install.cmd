@echo off
if not exist "%~dp0install.ps1" (
  echo Extract the whole ZIP first, then open install.cmd from the extracted folder.
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
)
echo.
pause
