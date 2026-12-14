# zamki_diag2.ps1 - diagnostika enkodera Pushkina (tolko chtenie): processy LC/mstsc, COM-porty, zanyat li COM3.
param([string]$st = 'x')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$r = @("== $st zamki_diag2 v1 $(Get-Date -Format s) user=$env:USERNAME")
Get-CimInstance Win32_Process | Where-Object { $_.Name -match 'LockCommander|mstsc|IronSDK' } | ForEach-Object { $r += "proc $($_.ProcessId) $($_.Name) start=$($_.CreationDate) cmd=$($_.CommandLine)" }
$r += 'SERIALCOMM:'
(Get-ItemProperty 'HKLM:\HARDWARE\DEVICEMAP\SERIALCOMM').PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $r += "  $($_.Name) = $($_.Value)" }
Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -match 'COM\d|USB.*Serial|IronLogic|CP210|FTDI|CH34' } | ForEach-Object { $r += "pnp: $($_.Name) status=$($_.Status)" }
foreach ($p in [IO.Ports.SerialPort]::GetPortNames()) { try { $sp = New-Object IO.Ports.SerialPort $p; $sp.Open(); $sp.Close(); $r += "$p : svoboden" } catch { $r += "$p : ZANYAT/oshibka $($_.Exception.Message)" } }
$r += "rdp file: " + ((Get-Content "$env:USERPROFILE\Desktop\1c.rdp" | Select-String 'redirectcomports|full address') -join ' | ')
$r += "policy: " + (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services\Client').RedirectionWarningDialogVersion
$fn = "$env:TEMP\zd2.txt"; ("$st;zamki_diag2;1/1`n" + ($r -join "`n")) | Out-File $fn -Encoding utf8
& curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F; Remove-Item $fn
