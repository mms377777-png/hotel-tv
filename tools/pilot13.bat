@echo off
rem pilot13.bat (06.12.2026, Siti): PILOT pereustanovki prilozheniya na TV 13 pod novym postoyannym klyuchom podpisi. Tri etapa po zapuskam runnera (marker-fajly): 1 - uninstall + install (pri oshibke otkat na v111) + vosstanovlenie nastroek, 2 - perezagruzka TV, 3 - proverka posle perezagruzki + ng_test. Tolko esli nomer 13 svoboden po 1S.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
if exist pilot13_s3.txt goto :eof
if not exist tvmap.txt goto :eof
if not exist guests.cfg goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
set "URL="
for /f "usebackq tokens=1,* delims==" %%a in ("guests.cfg") do if "%%a"=="url" set "URL=%%b"
set "S="
for /f "usebackq tokens=1-3 delims=	" %%a in ("tvmap.txt") do if "%%a"=="13" set "S=%%b"
if not defined S goto :eof
rem svoboden li nomer po 1S
del pl_g.txt >nul 2>&1
curl -sL -G -o pl_g.txt "%URL%" --data-urlencode "a=tvguest" --data-urlencode "h=city" --data-urlencode "k=hk1" --data-urlencode "r=13"
set "G="
if exist pl_g.txt set /p G=<pl_g.txt
if not "!G!"=="-" goto :eof
%A% devices > pl_d.txt 2>&1
findstr /c:"!S!" pl_d.txt | findstr /c:"device" | findstr /v /c:"offline" >nul || goto :eof
if exist pilot13_s2.txt goto :stage3
if exist pilot13_s1.txt goto :stage2

:stage1
rem APK: novyj (probe, novyj klyuch) i otkat v111 - oba dolzhny skachatsya do udaleniya
curl -sfL -o pl_new.apk https://github.com/mms377777-png/hotel-tv/releases/download/probe/hotel-tv.apk || goto :eof
curl -sfL -o pl_old.apk https://github.com/mms377777-png/hotel-tv/releases/download/v111-old/hotel-tv-v111.apk || goto :eof
for %%z in (pl_new.apk) do if %%~zz LSS 1000000 goto :eof
for %%z in (pl_old.apk) do if %%~zz LSS 1000000 goto :eof
rem rezervnaya kopiya nastroek TV (komnata, wifi, PIN) - ostayotsya tol'ko na stojke
%A% -s "!S!" shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml" > pl_prefs.xml 2>&1
findstr /c:"room" pl_prefs.xml >nul || goto :eof
findstr /c:"<map" pl_prefs.xml >nul || goto :eof
copy /y pl_prefs.xml pilot13_prefs_backup.xml >nul
echo x> pilot13_s1.txt
%A% -s "!S!" uninstall ru.hotelkms.tv > pl_u.txt 2>&1
%A% -s "!S!" install pl_new.apk > pl_i.txt 2>&1
set "WHICH=new"
findstr /c:"Success" pl_i.txt >nul || (
 set "WHICH=OTKAT-v111"
 %A% -s "!S!" install pl_old.apk > pl_i2.txt 2>&1
)
%A% -s "!S!" shell pm grant ru.hotelkms.tv android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
%A% -s "!S!" shell appops set ru.hotelkms.tv GET_USAGE_STATS allow >nul 2>&1
%A% -s "!S!" shell appops set ru.hotelkms.tv SYSTEM_ALERT_WINDOW allow >nul 2>&1
%A% -s "!S!" shell pm grant ru.hotelkms.tv com.android.providers.tv.permission.READ_EPG_DATA >nul 2>&1
%A% -s "!S!" shell am force-stop ru.hotelkms.tv
%A% -s "!S!" push pilot13_prefs_backup.xml /data/local/tmp/hp.xml >nul 2>&1
%A% -s "!S!" shell "run-as ru.hotelkms.tv sh -c 'mkdir -p shared_prefs; cp /data/local/tmp/hp.xml shared_prefs/hotel_tv.xml'" > pl_r.txt 2>&1
%A% -s "!S!" shell rm /data/local/tmp/hp.xml
%A% -s "!S!" shell cmd package set-home-activity ru.hotelkms.tv/.MainActivity >nul 2>&1
%A% -s "!S!" shell cmd role add-role-holder --user 0 android.app.role.HOME ru.hotelkms.tv >nul 2>&1
%A% -s "!S!" shell pm disable-user --user 0 com.google.android.tvlauncher >nul 2>&1
%A% -s "!S!" shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
ping -n 30 127.0.0.1 >nul
call :report stage1
goto :eof

:stage2
rem perezagruzka - proverka avtozapuska i otladki posle starta sistemy
echo x> pilot13_s2.txt
%A% -s "!S!" reboot
curl -s -o nul -m 20 -d "entry.1026545154=%%D0%%A1%%D0%%B8%%D1%%82%%D0%%B8%%3B%%D1%%81%%D1%%82%%D0%%BE%%D0%%B9%%D0%%BA%%D0%%B0%%3Bpilot13+stage2+reboot" "%F%"
goto :eof

:stage3
rem posle perezagruzki: prilozhenie samo zapustilos? otladka po wifi vkluchilas'? zatem ng_test (obe stupeni NetGuard)
call :report stage3
%A% -s "!S!" shell "run-as ru.hotelkms.tv sh -c 'mkdir -p files; touch files/ng_test'" > pl_t.txt 2>&1
echo x> pilot13_s3.txt
goto :eof

:report
del pl_x.txt >nul 2>&1
(echo Siti,pilot13,%~1,which=!WHICH!) > pl_log.txt
echo --- uninstall: >> pl_log.txt
if exist pl_u.txt type pl_u.txt >> pl_log.txt
echo --- install: >> pl_log.txt
if exist pl_i.txt type pl_i.txt >> pl_log.txt
if exist pl_i2.txt type pl_i2.txt >> pl_log.txt
echo --- version: >> pl_log.txt
%A% -s "!S!" shell dumpsys package ru.hotelkms.tv > pl_x.txt 2>&1
findstr /c:"versionName" pl_x.txt >> pl_log.txt
echo --- pid: >> pl_log.txt
%A% -s "!S!" shell pidof ru.hotelkms.tv >> pl_log.txt 2>&1
echo --- adb_wifi_enabled: >> pl_log.txt
%A% -s "!S!" shell settings get global adb_wifi_enabled >> pl_log.txt 2>&1
echo --- prefs room/hotel: >> pl_log.txt
%A% -s "!S!" shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml" > pl_x.txt 2>&1
findstr /c:"name=\"room\"" /c:"hotel_name" pl_x.txt >> pl_log.txt
echo --- ping 8.8.8.8 s TV: >> pl_log.txt
%A% -s "!S!" shell ping -c 2 -W 2 8.8.8.8 > pl_x.txt 2>&1
findstr /c:"packets" /c:"loss" /c:"rtt" pl_x.txt >> pl_log.txt
echo --- home: >> pl_log.txt
%A% -s "!S!" shell cmd role get-role-holders android.app.role.HOME >> pl_log.txt 2>&1
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@pl_log.txt" "%F%"
goto :eof
