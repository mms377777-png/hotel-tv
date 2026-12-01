@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 40
rem v40 (02.12.2026): snyat unauthorized-podklyucheniya (ot nih TV pokazyvayut gostyam okno "Razreshit otladku?"): adb disconnect vseh, zatem devices.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city disconnect %date% %time%) > dc.txt
start "" /b cmd /c "%A% disconnect > dd.txt 2>&1"
ping -n 8 127.0.0.1 >nul
type dd.txt >> dc.txt
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices: >> dc.txt
type nd.txt >> dc.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@dc.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
