# zamki_rdpdlg.ps1 - Windows 11: vozvrashchaet staroe okno preduprezhdeniya RDP (RedirectionWarningDialogVersion=1),
# chtoby galochki iz 1c.rdp (porty -> enkoder zamkov) rabotali bez ruchnoy otmetki. Plyus opis' avtozapuska Lock Commander (tolko chtenie).
param([string]$st = 'x')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$r = @("== $st zamki_rdpdlg v1 $(Get-Date -Format s) user=$env:USERNAME")
$adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$r += "elevated=$adm"
$k = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services\Client'
try { if (-not (Test-Path $k)) { New-Item -Path $k -Force -ErrorAction Stop | Out-Null }; New-ItemProperty -Path $k -Name RedirectionWarningDialogVersion -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null; $r += 'HKLM policy OK' } catch { $r += "HKLM policy FAIL: $($_.Exception.Message)" }
$r += "now: " + (Get-ItemProperty $k).RedirectionWarningDialogVersion
$r += 'autostart LC:'
$r += (Get-ChildItem "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup","$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp" | ForEach-Object { "  startup: $($_.Name)" })
foreach ($rk in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') { (Get-ItemProperty $rk).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $r += "  run $rk : $($_.Name) = $($_.Value)" } }
$r += "LC running: " + ((Get-Process LockCommander).Id -join ',')
$fn = "$env:TEMP\zrd.txt"; ("$st;zamki_rdpdlg;1/1`n" + ($r -join "`n")) | Out-File $fn -Encoding utf8
& curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F; Remove-Item $fn
