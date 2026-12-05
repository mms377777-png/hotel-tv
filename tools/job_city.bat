@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 61
rem v61 (05.12.2026): TV 14 (.2): prostaya diagnostika, kazhdaya chast otpravlyaetsya otdel'no.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-a %date% %time% > a14.txt
ping -n 3 -w 800 192.168.0.2 | findstr /i TTL >> a14.txt
arp -a 192.168.0.2 >> a14.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@a14.txt" "%F%"
echo city tv14-b %date% %time% > b14.txt
start "" /b cmd /c "%A% mdns services > m14.txt 2>&1"
start "" /b cmd /c "%A% devices > d14.txt 2>&1"
ping -n 9 127.0.0.1 >nul
findstr /c:"192.168.0.2:" m14.txt >> b14.txt
findstr /c:"192.168.0.2:" d14.txt >> b14.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@b14.txt" "%F%"
endlocal
goto :eof
