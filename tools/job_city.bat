@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 44
rem v44 (02.12.2026): TV 13 (ip .58): connect, devices, i esli avtorizovan - skript t13.sh na TV (serijnik, versiya, adb_allowed_connection_time=0). Bez vlozhennyh kavychek (v43 ne vypolnilsya).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city tv13 %date% %time%) > t13.txt
start "" /b cmd /c "%A% connect 192.168.0.58:5555 > t13c.txt 2>&1"
ping -n 10 127.0.0.1 >nul
type t13c.txt >> t13.txt
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices: >> t13.txt
type nd.txt >> t13.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t13.txt" "%F%"
findstr /c:"192.168.0.58:5555" nd.txt | findstr /c:"device " >nul
if errorlevel 1 goto :eof
echo getprop ro.serialno> t13.sh
echo dumpsys package ru.hotelkms.tv ^| grep versionName>> t13.sh
echo settings put global adb_allowed_connection_time 0>> t13.sh
echo settings get global adb_allowed_connection_time>> t13.sh
echo dumpsys window ^| grep mCurrentFocus>> t13.sh
%A% -s 192.168.0.58:5555 push t13.sh /data/local/tmp/t13.sh >nul 2>&1
start "" /b cmd /c "%A% -s 192.168.0.58:5555 shell sh /data/local/tmp/t13.sh > t13i.txt 2>&1"
ping -n 10 127.0.0.1 >nul
(echo city tv13-info & type t13i.txt) > t13o.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t13o.txt" "%F%"
endlocal
goto :eof
