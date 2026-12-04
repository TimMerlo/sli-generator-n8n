#!/bin/zsh
# MAC: double-click to start your local n8n at http://localhost:5678
# Stop it with Ctrl+C in this window. (On Windows use start_n8n.bat)
export PATH="$HOME/.local/node/bin:$PATH"

# This folder (where this file is). Workflows read it as $env.SLI_FOLDER
export SLI_FOLDER="$(cd "$(dirname "$0")" && pwd)"

export N8N_PORT=5678
# Only reachable from this Mac (not from other devices on your Wi-Fi)
export N8N_LISTEN_ADDRESS=127.0.0.1
# Safari refuses "secure" cookies on plain http://localhost; safe because n8n is local-only
export N8N_SECURE_COOKIE=false
export N8N_DIAGNOSTICS_ENABLED=false
export N8N_PERSONALIZATION_ENABLED=false
export GENERIC_TIMEZONE="Asia/Baku"
# n8n may only read/write files in this folder
export N8N_RESTRICT_FILE_ACCESS_TO="$SLI_FOLDER"
# Code nodes may use the bundled jszip library (to edit .docx files)
export NODE_FUNCTION_ALLOW_EXTERNAL=jszip
# Workflows may read $env.SLI_FOLDER. Local single-user instance only.
export N8N_BLOCK_ENV_ACCESS_IN_NODE=false

if [ ! -x "$HOME/.local/n8n/node_modules/.bin/n8n" ]; then
  echo "n8n is not installed in ~/.local/n8n"; read -k1; exit 1
fi
echo "SLI folder: $SLI_FOLDER"
cd "$HOME/.local/n8n" && exec ./node_modules/.bin/n8n start
