# zamki_hidelc.ps1 - Pushkin: zakryt Lock Commander i ubrat ego yarlyki v arhiv (vernut: zamki_hidelc.ps1 Pushkin restore).
param([string]$st = 'x', [string]$mode = 'hide')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$A = 'C:\hoteltv\_arhiv_LC'
$L = "$A\spisok.txt"
$r = @("== $st zamki_hidelc v1 mode=$mode $(Get-Date -Format s) user=$env:USERNAME")
New-Item -ItemType Directory -Force $A | Out-Null
if ($mode -eq 'restore') {
  foreach ($line in (Get-Content $L)) { $p = $line -split '\|'; if ($p.Count -eq 2 -and (Test-Path $p[1])) { Move-Item -Force $p[1] $p[0]; $r += "vernul $($p[0])" } }
} else {
  Get-Process LockCommander | ForEach-Object { $r += "zakryvayu proc $($_.Id)"; $_.CloseMainWindow() | Out-Null }
  Start-Sleep 3
  Get-Process LockCommander | ForEach-Object { $r += "kill proc $($_.Id)"; Stop-Process -Id $_.Id -Force }
  $sh = New-Object -ComObject WScript.Shell
  $dirs = @("$env:PUBLIC\Desktop", "$env:ProgramData\Microsoft\Windows\Start Menu") + (Get-ChildItem C:\Users -Directory | ForEach-Object { "$($_.FullName)\Desktop"; "$($_.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu"; "$($_.FullName)\OneDrive\Desktop" })
  $i = 0
  foreach ($d in $dirs) {
    if (-not (Test-Path $d)) { continue }
    Get-ChildItem $d -Recurse -Include *.lnk | ForEach-Object {
      $t = ''; try { $t = $sh.CreateShortcut($_.FullName).TargetPath } catch {}
      if ($_.Name -match 'Lock\s*Commander|LockCommander' -or $t -match 'LockCommander') {
        $i++; $dst = "$A\$i`_$($_.Name)"
        Move-Item -Force $_.FullName $dst
        if (Test-Path $dst) { Add-Content $L "$($_.FullName)|$dst"; $r += "ubral yarlyk $($_.FullName) -> $dst (target=$t)" } else { $r += "NE UBRAL $($_.FullName)" }
      }
    }
  }
  if ($i -eq 0) { $r += 'yarlykov LC ne naydeno' }
  foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run') {
    (Get-ItemProperty $k).PSObject.Properties | Where-Object { $_.Value -match 'LockCommander' } | ForEach-Object { $r += "AVTOZAPUSK $k $($_.Name) = $($_.Value)" }
  }
}
Get-Process LockCommander | ForEach-Object { $r += "OSTALSYA proc $($_.Id)" }
foreach ($p in [IO.Ports.SerialPort]::GetPortNames()) { try { $sp = New-Object IO.Ports.SerialPort $p; $sp.Open(); $sp.Close(); $r += "$p : svoboden" } catch { $r += "$p : ZANYAT/oshibka $($_.Exception.Message)" } }
Get-CimInstance Win32_Process | Where-Object { $_.Name -match 'mstsc' } | ForEach-Object { $r += "proc $($_.ProcessId) $($_.Name) start=$($_.CreationDate)" }
$fn = "$env:TEMP\zhl.txt"; ("$st;zamki_hidelc;1/1`n" + ($r -join "`n")) | Out-File $fn -Encoding utf8
& curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F; Remove-Item $fn
