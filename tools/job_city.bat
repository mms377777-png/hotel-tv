@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 33
rem v33 (02.12.2026): tolko chtenie - pochemu stoyka ne vidit ni odnogo TV: set stoyki, arp, mdns, every/tvcare nastroyki, spisok adb.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo city net-audit %date% %time%
ipconfig | findstr /i "IPv4 Shlyuz Gateway Adres"
echo --- arp:
arp -a
echo --- mdns:
%A% mdns services
echo --- devices:
%A% devices
echo --- tv_ips.txt:
if exist tv_ips.txt type tv_ips.txt
echo --- every_city (connect):
findstr /i "connect" every_city.bat
echo --- ping 192.168.1.1 / 192.168.0.1:
ping -n 1 -w 800 192.168.1.1 | findstr /i "TTL"
ping -n 1 -w 800 192.168.0.1 | findstr /i "TTL"
echo ===== END
) > na.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@na.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
