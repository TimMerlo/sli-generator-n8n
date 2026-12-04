@echo off
REM WINDOWS: double-click to start your local n8n at http://localhost:5678
REM Stop it with Ctrl+C in this window. (On Mac use start_n8n.command)
setlocal
if exist "%USERPROFILE%\.local\node\node.exe" set "PATH=%USERPROFILE%\.local\node;%PATH%"
REM Trust the Windows certificate store too (company networks that inspect HTTPS)
set "NODE_OPTIONS=--use-system-ca"

REM This folder (where this file is). Workflows read it as $env.SLI_FOLDER
set "SLI_DIR=%~dp0"
if "%SLI_DIR:~-1%"=="\" set "SLI_DIR=%SLI_DIR:~0,-1%"
set "SLI_FOLDER=%SLI_DIR:\=/%"

set N8N_PORT=5678
REM Only reachable from this computer
set N8N_LISTEN_ADDRESS=127.0.0.1
set N8N_SECURE_COOKIE=false
set N8N_DIAGNOSTICS_ENABLED=false
set N8N_PERSONALIZATION_ENABLED=false
set GENERIC_TIMEZONE=Asia/Baku
REM n8n may only read/write files in this folder
set "N8N_RESTRICT_FILE_ACCESS_TO=%SLI_DIR%"
REM Code nodes may use jszip (to edit .docx files)
set NODE_FUNCTION_ALLOW_EXTERNAL=jszip
REM Workflows may read $env.SLI_FOLDER. Local single-user instance only.
set N8N_BLOCK_ENV_ACCESS_IN_NODE=false

if not exist "%USERPROFILE%\.local\n8n\node_modules\.bin\n8n.cmd" (
  echo n8n is not installed yet. Run windows\install_n8n.bat first.
  pause
  exit /b 1
)
echo SLI folder: %SLI_FOLDER%
REM open the SLI form in the browser once n8n has had time to start
start "" /min cmd /c "timeout /t 40 /nobreak >nul & start "" http://localhost:5678/form/sli"
cd /d "%USERPROFILE%\.local\n8n"
call node_modules\.bin\n8n.cmd start
pause
