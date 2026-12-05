@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 63
rem v63 (05.12.2026): TV 14 (.2) posle vklyucheniya iz rozetki: pytaemsya podklyuchitsya i snyat setevuyu diagnostiku TV (marshrut, ping 8.8.8.8, Wi-Fi). Tolko chtenie.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-d %date% %time% > e14.txt
ping -n 2 -w 800 192.168.0.2 | findstr /i TTL >> e14.txt
start "" /b cmd /c "%A% mdns services > m14.txt 2>&1"
ping -n 7 127.0.0.1 >nul
findstr /c:"192.168.0.2:" m14.txt >> e14.txt
set "HP="
for /f "tokens=3" %%h in ('findstr /c:"_adb-tls-connect" m14.txt ^| findstr /c:"192.168.0.2:"') do set "HP=%%h"
if defined HP start "" /b cmd /c "%A% connect !HP! > e14t.txt 2>&1"
start "" /b cmd /c "%A% connect 192.168.0.2:5555 > e14p.txt 2>&1"
ping -n 12 127.0.0.1 >nul
echo --- TLS: >> e14.txt
if exist e14t.txt type e14t.txt >> e14.txt
echo --- 5555: >> e14.txt
type e14p.txt >> e14.txt
start "" /b cmd /c "%A% devices > d14.txt 2>&1"
ping -n 6 127.0.0.1 >nul
findstr /c:"192.168.0.2:" d14.txt >> e14.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@e14.txt" "%F%"
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0.2:" d14.txt') do if "%%b"=="device" set "ID=%%a"
if not defined ID goto :end
echo city tv14-net %date% %time% > n14.txt
start "" /b cmd /c "%A% -s !ID! shell ip -4 route > n1.txt 2>&1"
start "" /b cmd /c "%A% -s !ID! shell ping -c 2 -W 2 8.8.8.8 > n2.txt 2>&1"
start "" /b cmd /c "%A% -s !ID! shell ping -c 2 -W 2 192.168.0.1 > n3.txt 2>&1"
start "" /b cmd /c "%A% -s !ID! shell ip -4 addr show wlan0 > n4.txt 2>&1"
ping -n 10 127.0.0.1 >nul
for %%f in (n1 n2 n3 n4) do (echo --- %%f >> n14.txt & if exist %%f.txt type %%f.txt >> n14.txt)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@n14.txt" "%F%"
:end
endlocal
goto :eof
