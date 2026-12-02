@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 52
rem v52 (02.12.2026): zapuskaem q5fix.bat napryamuyu s otladkoj (pochemu zapis Wi-Fi na TV 5 ne vypolnilas).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city q5-debug %date% %time%) > dbg.txt
if defined WSSID (echo WSSID zadan) else (echo WSSID NE zadan) >> dbg.txt
if exist wifi.cmd (echo wifi.cmd est) else (echo wifi.cmd NET) >> dbg.txt
if exist q5_done.txt (echo q5_done est) else (echo q5_done net) >> dbg.txt
dir /b q5fix.bat >> dbg.txt 2>&1
curl -sfL -o q5fix.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/q5fix.bat
call q5fix.bat
if exist q5_done.txt (echo posle: q5_done est) else (echo posle: q5_done net) >> dbg.txt
findstr /c:"mCurrentFocus" w5.txt >> dbg.txt 2>&1
type nul > nul
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@dbg.txt" "%F%"
endlocal
goto :eof
