@echo off
taskkill /fi "WINDOWTITLE eq POC-WebServer" /f >nul 2>&1
msiexec /x "%~dp0build\poc-3-post-actions.msi" /q
