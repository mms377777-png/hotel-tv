# zamki_rdp.ps1 - kak stoyka podklyuchaetsya k serveru 1S (RDP): fayly .rdp, nastroyki klienta, politiki pereadresacii portov.
# TOLKO CHTENIE. Paroli (password 51:b:...) ne vyvodyatsya.
param([string]$st = 'x')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$out = New-Object System.Collections.Generic.List[string]
function W($s) { $out.Add([string]$s) }
W "== $st zamki_rdp v1 $(Get-Date -Format s)"
W "== Fayly .rdp"
$roots = @('C:\Users\Public\Desktop')
Get-ChildItem 'C:\Users' -Directory | ForEach-Object { $roots += "$($_.FullName)\Desktop"; $roots += "$($_.FullName)\Documents"; $roots += "$($_.FullName)\OneDrive\Desktop"; $roots += "$($_.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu" }
foreach ($r in $roots) {
  Get-ChildItem $r -Recurse -Depth 2 -Include *.rdp,*.lnk -Force | ForEach-Object {
    if ($_.Extension -eq '.lnk') {
      $l = (New-Object -ComObject WScript.Shell).CreateShortcut($_.FullName)
      if ($l.TargetPath -match 'mstsc|rdp' -or $l.Arguments -match '\.rdp|/v:') { W ("LNK | {0} -> {1} {2}" -f $_.FullName, $l.TargetPath, $l.Arguments) }
    } else {
      W ("RDP | {0} | {1}" -f $_.FullName, $_.LastWriteTime.ToString('s'))
      Get-Content $_.FullName | Where-Object { $_ -notmatch '^password' -and $_ -match 'full address|server port|username|redirect|devicestoredirect|drivestoredirect|camerastoredirect|usbdevicestoredirect|remoteapplication|gatewayhostname|prompt' } | ForEach-Object { W "   > $_" }
    }
  }
}
W "== Klient RDP: servery (HKCU)"
Get-ChildItem 'HKCU:\Software\Microsoft\Terminal Server Client\Servers' | ForEach-Object { W ("SRV | {0} | user={1}" -f $_.PSChildName, (Get-ItemProperty $_.PSPath).UsernameHint) }
Get-ItemProperty 'HKCU:\Software\Microsoft\Terminal Server Client\Default' | Out-String -Width 300 | ForEach-Object { W "MRU | $_" }
W "== Politiki RDP (klient i sistema)"
foreach ($k in 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services','HKCU:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services','HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services\Client') {
  $p = Get-ItemProperty $k
  if ($p) { $p.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { W ("POL | {0} | {1} = {2}" -f $k, $_.Name, $_.Value) } } else { W "POL | $k | net" }
}
W "== Zapushchennye mstsc / LockCommander (kto vladelec)"
Get-CimInstance Win32_Process -Filter "Name='mstsc.exe' or Name='LockCommander.exe' or Name='msrdc.exe'" | ForEach-Object { $o = Invoke-CimMethod -InputObject $_ -MethodName GetOwner; W ("PROC | {0} | {1} | {2}\{3} | start {4}" -f $_.Name, $_.CommandLine, $o.Domain, $o.User, $_.CreationDate) }
W "== COM3 svoboden? (probnoe otkrytie na 1 sekundu, nichego ne pishem)"
try { $sp = New-Object System.IO.Ports.SerialPort 'COM3'; $sp.Open(); W 'COM3: otkrylsya - port svoboden (LockCommander ego ne derzhit)'; $sp.Close() } catch { W ("COM3: zanyat/oshibka - " + $_.Exception.Message) }
W "== konec"
$chunks = New-Object System.Collections.Generic.List[string]; $cur = ''
foreach ($line in $out) { if (($cur.Length + $line.Length) -gt 6000) { $chunks.Add($cur); $cur = '' }; $cur += $line + "`n" }
if ($cur) { $chunks.Add($cur) }
if ($st -eq 'test') { $chunks | Set-Content "$env:TEMP\zrdp_test.txt" -Encoding utf8; exit }
$m = $chunks.Count
for ($i = 0; $i -lt $m; $i++) {
  $fn = "C:\hoteltv\zrdp_$i.txt"
  ("$st;zamki_rdp;$($i+1)/$m`n" + $chunks[$i]) | Out-File -FilePath $fn -Encoding utf8
  & curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F
  Remove-Item $fn; Start-Sleep -Milliseconds 700
}
