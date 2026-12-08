Remove-Item (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Fake Uninstall Test.lnk') -Force -ErrorAction SilentlyContinue
Remove-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\FakeUninstallTest' -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:TEMP\fake-uninstall-marker.txt" -Force -ErrorAction SilentlyContinue
'cleaned'
