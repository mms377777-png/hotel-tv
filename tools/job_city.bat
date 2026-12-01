@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 34
rem v34 (02.12.2026): tolko chtenie, KAZHDAYA adb-komanda v fone s ogranicheniem ~10 s (v33 povisla na adb): set stoyki, arp, mdns, devices, tvmap, rooms_sn.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo city net-audit2 %date% %time%
ipconfig | findstr /i "IPv4 Gateway"
echo --- arp:
arp -a
echo --- tvmap:
if exist tvmap.txt type tvmap.txt
echo --- rooms_sn:
if exist rooms_sn.txt type rooms_sn.txt
echo --- ping gw:
ping -n 1 -w 800 192.168.1.1 | findstr /i "TTL"
ping -n 1 -w 800 192.168.0.1 | findstr /i "TTL"
) > nb.txt 2>&1
start "" /b cmd /c "%A% devices > nd.txt 2>&1"
start "" /b cmd /c "%A% mdns services > nm.txt 2>&1"
ping -n 11 127.0.0.1 >nul
(
echo --- adb devices:
if exist nd.txt type nd.txt
echo --- mdns:
if exist nm.txt type nm.txt
echo ===== END
) >> nb.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@nb.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
del nd.txt nm.txt 2>nul
endlocal
goto :eof
