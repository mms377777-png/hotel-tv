@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 35
rem v35 (02.12.2026): mdns vidit TV, no adb devices pust - probuem adb connect i pishem otvet (kazhdyy vyzov v fone, ~12 s). Tolko podklyuchenie, nichego na TV ne menyaet.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city adb-connect %date% %time% & whoami & echo USERPROFILE=%USERPROFILE% & dir /b "%USERPROFILE%\.android" 2^>nul & %A% version) > nc.txt 2>&1
start "" /b cmd /c "%A% mdns services > nm.txt 2>&1"
ping -n 8 127.0.0.1 >nul
type nm.txt >> nc.txt
set /a K=0
for /f "delims=" %%L in ('findstr /c:"_adb-tls-connect" nm.txt') do (
  set "HP="
  for %%h in (%%L) do set "HP=%%h"
  set /a K+=1
  echo --- connect !HP! >> nc.txt
  start "" /b cmd /c "%A% connect !HP! > cn!K!.txt 2>&1"
)
ping -n 13 127.0.0.1 >nul
for /l %%i in (1,1,!K!) do (if exist cn%%i.txt (type cn%%i.txt >> nc.txt & del cn%%i.txt))
echo --- connect 5555 x3 >> nc.txt
for %%i in (23 249 12) do start "" /b cmd /c "%A% connect 192.168.0.%%i:5555 > c5_%%i.txt 2>&1"
ping -n 9 127.0.0.1 >nul
for %%i in (23 249 12) do (if exist c5_%%i.txt (type c5_%%i.txt >> nc.txt & del c5_%%i.txt))
start "" /b cmd /c "%A% devices -l > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices: >> nc.txt
type nd.txt >> nc.txt
echo ===== END >> nc.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@nc.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
