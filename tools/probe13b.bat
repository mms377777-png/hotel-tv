@echo off
rem probe13b.bat (06.12.2026): PROBA NetGuard na TV 13 Siti (kogda svoboden po 1S): stavim probnyy APK (reliz probe) i kladem files\ng_test - prilozhenie samo vypolnit obe stupeni (reassociate/reconnect/adb, wifi off-on) i napishet v zhurnal, chto vernula sistema (stroki "netguard"). Odin raz (metka probe13b_done.txt). Ne trogaet klyuch.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if exist probe13b_done.txt goto :eof
if not exist tvmap.txt goto :eof
if not exist guests.cfg goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "URL="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do if "%%a"=="url" set "URL=%%b"
set "S="
for /f "usebackq tokens=1-3 delims=	" %%a in ("tvmap.txt") do if "%%a"=="13" set "S=%%b"
if not defined S goto :eof
del pb_g.txt >nul 2>&1
curl -sL -G -o pb_g.txt "%URL%" --data-urlencode "a=tvguest" --data-urlencode "h=city" --data-urlencode "k=hk1" --data-urlencode "r=13"
set "G="
if exist pb_g.txt set /p G=<pb_g.txt
if not "!G!"=="-" goto :eof
curl -sfL -o probe.apk https://github.com/mms377777-png/hotel-tv/releases/download/probe/hotel-tv.apk || goto :eof
%A% -s "!S!" install -r probe.apk > pb_i.txt 2>&1
findstr /c:"Success" pb_i.txt >nul || (findstr /c:"not found" /c:"offline" pb_i.txt >nul && goto :eof)
%A% -s "!S!" shell pm grant ru.hotelkms.tv android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
%A% -s "!S!" shell am force-stop ru.hotelkms.tv
%A% -s "!S!" shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
ping -n 20 127.0.0.1 >nul
%A% -s "!S!" shell "run-as ru.hotelkms.tv sh -c 'mkdir -p files; touch files/ng_test'" > pb_t.txt 2>&1
(echo Siti;probe13b;13;install:& type pb_i.txt & echo ng_test:& type pb_t.txt) > pb_log.txt
curl -s -o nul --data-urlencode "entry.1026545154@pb_log.txt" "%F%"
echo x> probe13b_done.txt
endlocal
goto :eof
