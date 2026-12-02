@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 48
rem v48 (02.12.2026): TV 4 (.10) - okno ne vidno: ping, disconnect, connect zanovo (okno poyavitsya pri novom podklyuchenii), status.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city tv4 %date% %time% & ping -n 2 -w 800 192.168.0.10 | findstr /i "TTL") > t4.txt 2>&1
start "" /b cmd /c "%A% disconnect 192.168.0.10:5555 > t4d.txt 2>&1"
ping -n 5 127.0.0.1 >nul
start "" /b cmd /c "%A% connect 192.168.0.10:5555 > t4c.txt 2>&1"
ping -n 10 127.0.0.1 >nul
echo --- disconnect: >> t4.txt & type t4d.txt >> t4.txt
echo --- connect: >> t4.txt & type t4c.txt >> t4.txt
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices: >> t4.txt & type nd.txt >> t4.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t4.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
