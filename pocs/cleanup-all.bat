@echo off
echo === Cleaning up all POCs ===
echo.

set "base=%~dp0"

for %%d in (
    mst\5-lnk
    mst\4-dotnet
    mst\3-post-actions
    mst\2-jscript
    mst\1-exe
    msi\7-dotnet-backdoor
    msi\6-com-hijack
    msi\5-lnk
    msi\4-dotnet
    msi\3-post-actions
    msi\2-jscript
    msi\1-exe
) do (
    if exist "%base%%%d\cleanup.bat" (
        echo --- %%d
        call "%base%%%d\cleanup.bat"
    )
)

echo.
echo === Done ===
