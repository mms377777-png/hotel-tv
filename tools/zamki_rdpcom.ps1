# zamki_rdpcom.ps1 - vklyuchaet redirectcomports:i:1 v Desktop\1c.rdp stoyki (kopiya 1c.rdp.bak_zamki). Bol'she nichego ne menyaet.
param([string]$st = 'x')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$r = @("== $st zamki_rdpcom v1 $(Get-Date -Format s)")
$f = Get-ChildItem 'C:\Users\*\Desktop\1c.rdp' | Select-Object -First 1
if ($f) {
  $bak = $f.FullName + '.bak_zamki'
  if (-not (Test-Path $bak)) { Copy-Item $f.FullName $bak }
  $raw = [IO.File]::ReadAllText($f.FullName)
  $enc = [Text.Encoding]::Unicode; if ($raw -notmatch "`0" -and ([IO.File]::ReadAllBytes($f.FullName))[0] -ne 0xFF) { $enc = [Text.Encoding]::UTF8 }
  $t = [IO.File]::ReadAllText($f.FullName, $enc)
  if ($t -match 'redirectcomports:i:\d') { $t = $t -replace 'redirectcomports:i:\d', 'redirectcomports:i:1' } else { $t = $t.TrimEnd() + "`r`nredirectcomports:i:1`r`n" }
  [IO.File]::WriteAllText($f.FullName, $t, $enc)
  $r += "file $($f.FullName) enc=$($enc.WebName) bak=$(Test-Path $bak)"
  $r += (Get-Content $f.FullName | Select-String 'redirectcomports|redirectdrives|drivestoredirect' | ForEach-Object { "  > $_" })
} else { $r += 'net 1c.rdp' }
$fn = "$env:TEMP\zrc.txt"; ("$st;zamki_rdpcom;1/1`n" + ($r -join "`n")) | Out-File $fn -Encoding utf8
& curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F; Remove-Item $fn
