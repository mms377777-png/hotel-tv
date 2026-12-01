@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 43
rem v43 (02.12.2026): stoyka podtverdila okno na TV 13 (ip .58, sn ...2584021): podklyuchaemsya odin raz, chitaem sostoyanie, stavim adb_allowed_connection_time=0. Ask-rezhim ostaetsya.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city tv13 %date% %time%) > t13.txt
start "" /b cmd /c "%A% connect 192.168.0.58:5555 > t13c.txt 2>&1"
ping -n 10 127.0.0.1 >nul
type t13c.txt >> t13.txt
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices: >> t13.txt
type nd.txt >> t13.txt
findstr /c:"192.168.0.58:5555" nd.txt | findstr /c:"device " >nul && (
  start "" /b cmd /c "%A% -s 192.168.0.58:5555 shell ""getprop ro.serialno; dumpsys package ru.hotelkms.tv | grep versionName; settings put global adb_allowed_connection_time 0; settings get global adb_allowed_connection_time; dumpsys window | grep mCurrentFocus"" > t13i.txt 2>&1"
  ping -n 10 127.0.0.1 >nul
  echo --- info: >> t13.txt
  type t13i.txt >> t13.txt
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t13.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
