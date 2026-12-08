$d = '$PSScriptRoot'
$lnk = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Fake Uninstall Test.lnk'
$ws = New-Object -ComObject WScript.Shell
$s = $ws.CreateShortcut($lnk); $s.TargetPath = "$d\FakeUninstallTest.exe"; $s.Save()
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\FakeUninstallTest'
New-Item $k -Force | Out-Null
Set-ItemProperty $k DisplayName 'Fake Uninstall Test'
Set-ItemProperty $k InstallLocation $d
Set-ItemProperty $k UninstallString "`"$d\FakeRemover.exe`" /uninstall FakeUninstallTest"
Set-ItemProperty $k Publisher 'Example'
'ok'
