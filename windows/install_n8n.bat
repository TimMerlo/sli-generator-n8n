@echo off
REM WINDOWS: installs n8n 2.49.8 into %USERPROFILE%\.local\n8n (no admin rights needed)
REM and loads the two SLI workflows into it. Safe to run again.
setlocal
if exist "%USERPROFILE%\.local\node\node.exe" set "PATH=%USERPROFILE%\.local\node;%PATH%"
REM Trust the Windows certificate store too (company networks that inspect HTTPS)
set "NODE_OPTIONS=--use-system-ca"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js was not found. Do step 2 of WINDOWS_SETUP.txt first.
  pause
  exit /b 1
)
echo Node.js version:
node -v
for /f "tokens=1 delims=v." %%a in ('node -v') do set "NODE_MAJOR=%%a"
if %NODE_MAJOR% LSS 24 (
  echo n8n needs Node.js 24 or newer. Install Node.js 24 LTS - see step 2 of WINDOWS_SETUP.txt.
  pause
  exit /b 1
)

REM the SLI_Generator folder = one level above this file
set "SLI_DIR=%~dp0.."
for %%i in ("%SLI_DIR%") do set "SLI_DIR=%%~fi"

if not exist "%USERPROFILE%\.local\n8n" mkdir "%USERPROFILE%\.local\n8n"
cd /d "%USERPROFILE%\.local\n8n"
if not exist package.json call npm init -y >nul
echo.
echo Installing n8n 2.49.8 - this takes 5 to 15 minutes...
call npm install n8n@2.49.8
if errorlevel 1 (
  echo.
  echo Installation failed. Copy the error above and send it to Claude, or ask IT.
  pause
  exit /b 1
)

echo.
echo Loading the workflows into n8n...
call node_modules\.bin\n8n.cmd import:workflow --input="%SLI_DIR%\n8n\SLI_Generator_workflow.json"
call node_modules\.bin\n8n.cmd import:workflow --input="%SLI_DIR%\n8n\Setup_HS_codes_table.json"
call node_modules\.bin\n8n.cmd publish:workflow --id=SLIgenLocal00001
echo.
echo Done. Now double-click start_n8n.bat in the SLI_Generator folder.
pause
