@echo off
rem probe13.bat (06.12.2026): PROBA na odnom TV Siti (nomer 13, kogda svoboden po 1S): stavim probnyy APK (reliz probe, vetka tvname: TV sam zabiraet imya gostya po lichnomu klyuchu) i kladem klyuch v files\tv_key.txt. Odin raz (metka probe13_done.txt). Klyuch nikuda ne pechataetsya.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if exist probe13_done.txt goto :eof
if not exist tvmap.txt goto :eof
if not exist guests.cfg goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "URL=" & set "KEY="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do (
  if "%%a"=="url" set "URL=%%b"
  if "%%a"=="key" set "KEY=%%b"
)
if not defined KEY goto :eof
set "KEY=!KEY: =!"
set "S=" & set "VV="
for /f "usebackq tokens=1-3 delims=	" %%a in ("tvmap.txt") do if "%%a"=="13" (set "S=%%b" & set "VV=%%c")
if not defined S goto :eof
del pr_g.txt >nul 2>&1
curl -sL -G -o pr_g.txt "%URL%" --data-urlencode "a=tvguest" --data-urlencode "h=city" --data-urlencode "k=hk1" --data-urlencode "r=13"
set "G="
if exist pr_g.txt set /p G=<pr_g.txt
if not "!G!"=="-" goto :eof
del pr_k.txt >nul 2>&1
curl -sL -G -o pr_k.txt "%URL%" --data-urlencode "a=tvkey" --data-urlencode "h=city" --data-urlencode "r=13" --data-urlencode "k=!KEY!"
set "TK="
if exist pr_k.txt set /p TK=<pr_k.txt
if not defined TK goto :eof
set "RES=ustanovka-propushchena"
if not "!VV!"=="114" (
  curl -sfL -o probe.apk https://github.com/mms377777-png/hotel-tv/releases/download/probe/hotel-tv.apk || goto :eof
  %A% -s "!S!" install -r probe.apk > pr_i.txt 2>&1
  findstr /c:"Success" pr_i.txt >nul && (set "RES=ustanovka-ok") || (set "RES=ustanovka-oshibka")
  %A% -s "!S!" shell pm grant ru.hotelkms.tv android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
)
if "!RES!"=="ustanovka-oshibka" (
  findstr /c:"not found" /c:"offline" pr_i.txt >nul && goto :eof
  (echo Siti;probe13;13;!RES! & type pr_i.txt) > pr_log.txt
  curl -s -o nul --data-urlencode "entry.1026545154@pr_log.txt" "%F%"
  goto :eof
)
<nul set /p "=!TK!" > tv_key.txt
%A% -s "!S!" push tv_key.txt /data/local/tmp/tv_key.txt >nul 2>&1
%A% -s "!S!" shell am force-stop ru.hotelkms.tv
%A% -s "!S!" shell "run-as ru.hotelkms.tv sh -c 'mkdir -p files; cp /data/local/tmp/tv_key.txt files/tv_key.txt'"
%A% -s "!S!" shell rm /data/local/tmp/tv_key.txt
del tv_key.txt >nul 2>&1
%A% -s "!S!" shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
%A% -s "!S!" shell "run-as ru.hotelkms.tv ls -l files/tv_key.txt" > pr_l.txt 2>&1
(echo Siti;probe13;13;!RES! klyuch-zapisan: & type pr_l.txt) > pr_log.txt
curl -s -o nul --data-urlencode "entry.1026545154@pr_log.txt" "%F%"
echo x> probe13_done.txt
endlocal
goto :eof
