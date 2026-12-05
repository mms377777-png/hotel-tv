@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 62
rem v62 (05.12.2026): TV 14 (.2) v seti, adb reklamiruet - podklyuchaemsya na TLS-port iz mdns i :5555, pishem otvety.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-c %date% %time% > c14.txt
start "" /b cmd /c "%A% mdns services > m14.txt 2>&1"
ping -n 7 127.0.0.1 >nul
set "HP="
for /f "tokens=3" %%h in ('findstr /c:"_adb-tls-connect" m14.txt ^| findstr /c:"192.168.0.2:"') do set "HP=%%h"
echo HP=!HP! >> c14.txt
if defined HP start "" /b cmd /c "%A% connect !HP! > c14t.txt 2>&1"
start "" /b cmd /c "%A% connect 192.168.0.2:5555 > c14p.txt 2>&1"
ping -n 12 127.0.0.1 >nul
echo --- TLS: >> c14.txt
if exist c14t.txt type c14t.txt >> c14.txt
echo --- 5555: >> c14.txt
type c14p.txt >> c14.txt
start "" /b cmd /c "%A% devices > d14.txt 2>&1"
ping -n 6 127.0.0.1 >nul
findstr /c:"192.168.0.2:" d14.txt >> c14.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@c14.txt" "%F%"
endlocal
goto :eof
