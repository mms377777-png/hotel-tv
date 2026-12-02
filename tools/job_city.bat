@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 53
rem v53 (02.12.2026): otladka q5fix: kakie peremennye zadany (parol ne pechataem), proshla li proverka TV, ostatok.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city q5-debug2 %date% %time% > dbg.txt
set "L=0"
if defined WSSID echo WSSID zadan, SSID=%WSSID% >> dbg.txt
if not defined WSSID echo WSSID NE zadan >> dbg.txt
if defined WPASS echo WPASS zadan >> dbg.txt
if not defined WPASS echo WPASS NE zadan >> dbg.txt
if exist wifi.cmd echo wifi.cmd est >> dbg.txt
if not exist wifi.cmd echo wifi.cmd NET >> dbg.txt
if exist q5_done.txt echo q5_done est >> dbg.txt
if not exist q5_done.txt echo q5_done net >> dbg.txt
%A% devices > dv.txt 2>&1
findstr /c:"192.168.0.249:5555" dv.txt >> dbg.txt 2>&1
findstr /c:"192.168.0.249:5555" dv.txt | findstr /v /c:"unauthorized" | findstr /c:"device" >nul
echo proverka TV errorlevel=%errorlevel% >> dbg.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@dbg.txt" "%F%"
endlocal
goto :eof
