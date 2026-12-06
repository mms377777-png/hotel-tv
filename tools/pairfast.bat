@echo off
rem pairfast.bat (06.12.2026, Siti): vremenno - kod sopryazheniya TV 14 zabirat kazhdye 30 s (vmesto 5 min): tvpair -> adb pair -> ustanovka. Tsikl ~4.5 min, zapuskaetsya iz every_city kazhdye 5 min. Rabotaet tolko 06-07.12.2026 i do pervogo uspeshnogo sopryazheniya (pf_done.txt).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if exist pf_done.txt goto :eof
echo %date%| findstr /c:"06.12.2026" /c:"07.12.2026" >nul || goto :eof
if not exist guests.cfg goto :eof
set "A=platform-tools\adb.exe"
set "H=city"
set "URL="
set "KEY="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do (
  if "%%a"=="url" set "URL=%%b"
  if "%%a"=="key" set "KEY=%%b"
)
if not defined KEY goto :eof
set "KEY=!KEY: =!"
for /l %%t in (1,1,9) do (
 if not exist pf_done.txt (
  del pf_tvp.txt >nul 2>&1
  curl -sL -G -o pf_tvp.txt "!URL!" --data-urlencode "a=tvpair" --data-urlencode "h=city" --data-urlencode "k=!KEY!"
  if exist pf_tvp.txt for /f "usebackq tokens=1-4 delims=|" %%a in ("pf_tvp.txt") do call :pair %%a %%b %%c %%d
  ping -n 31 127.0.0.1 >nul
 )
)
endlocal
goto :eof

:pair
set "PID=%~1" & set "PRM=%~2" & set "PHP=%~3" & set "PCD=%~4"
set "PRES=fail"
%A% pair %PHP% %PCD% > pair_out.txt 2>&1
findstr /c:"Successfully paired" pair_out.txt >nul || goto :prep
set "PRES=noconn"
for /f "tokens=1 delims=:" %%i in ("%PHP%") do set "PIP=%%i"
ping -n 4 127.0.0.1 >nul
set "PH="
for /f "delims=" %%L in ('%A% mdns services 2^>nul ^| findstr /c:"!PIP!:" ^| findstr _adb-tls-connect') do (for %%h in (%%L) do set "PH=%%h")
if not defined PH goto :prep
%A% connect !PH! >nul 2>&1
set "PSN="
for /f %%s in ('%A% -s !PH! shell getprop ro.serialno') do set "PSN=%%s"
if not defined PSN goto :prep
findstr /b "!PSN! " rooms_sn.txt >nul 2>&1 || (echo !PSN! %PRM%)>> rooms_sn.txt
set "ONLY=!PH!"
curl -sfL -o inst_city.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/city.bat
call inst_city.bat > inst_pair.txt 2>&1
set "ONLY="
cd /d C:\hoteltv
set "PRES=ok"
echo x> pf_done.txt
curl -s -o nul --data-urlencode "entry.1026545154@install_log.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
:prep
curl -sL -G -o nul "!URL!" --data-urlencode "a=tvpaired" --data-urlencode "k=!KEY!" --data-urlencode "id=%PID%" --data-urlencode "r=!PRES!"
(echo Siti;pairfast;%PRM%;!PRES!)> pf_log.txt
curl -s -o nul -m 20 --data-urlencode "entry.1026545154@pf_log.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
goto :eof
