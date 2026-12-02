@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 45
rem v45 (02.12.2026): TV 13 (ip .58) avtorizovan. Stavim adb_allowed_connection_time=0 i chitaem seriynik/versiyu/fokus. Komandy napryamuyu (v44: sh-skript s CRLF ne rabotaet).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "D=192.168.0.58:5555"
(echo city tv13-info2 %date% %time%) > t13.txt
start "" /b cmd /c "%A% -s %D% shell settings put global adb_allowed_connection_time 0 > a1.txt 2>&1"
start "" /b cmd /c "%A% -s %D% shell settings get global adb_allowed_connection_time > a2.txt 2>&1"
start "" /b cmd /c "%A% -s %D% shell getprop ro.serialno > a3.txt 2>&1"
start "" /b cmd /c "%A% -s %D% shell pm dump ru.hotelkms.tv ^| findstr versionName > a4.txt 2>&1"
ping -n 10 127.0.0.1 >nul
for %%f in (a1 a2 a3 a4) do (echo --- %%f: >> t13.txt & if exist %%f.txt type %%f.txt >> t13.txt)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t13.txt" "%F%"
endlocal
goto :eof
