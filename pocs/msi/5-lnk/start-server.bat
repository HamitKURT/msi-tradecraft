@echo off
echo [*] Starting HTTP server on port 8000...
echo [*] Press Ctrl+C to stop.
cd /d "%~dp0www"
uv run --no-project -m http.server 8000
