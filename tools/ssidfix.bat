@echo off
setlocal enabledelayedexpansion
rem ssidfix.bat <ip> <komnata> (02.12.2026): zapisat komnatu + Wi-Fi (WSSID/WPASS iz wifi.cmd) v nastroyki TV, chtoby pokazyvalsya QR. Tolko kogda na ekrane nashe prilozhenie. Odin raz na komnatu (metka sf_done_<komnata>.txt). Parol ne pechataetsya.
cd /d C:\hoteltv
set "IP=%~1"
set "ROOM=%~2"
if "%IP%"=="" goto :eof
if exist sf_done_%ROOM%.txt goto :eof
if exist wifi.cmd call wifi.cmd
if not defined WSSID goto :eof
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
%A% devices > sf_dv.txt 2>&1
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"%IP%" sf_dv.txt') do if "%%b"=="device" set "ID=%%a"
if not defined ID goto :eof
del sf_w.txt >nul 2>&1
start "" /b cmd /c "%A% -s %ID% shell dumpsys window > sf_w.txt 2>&1"
ping -n 9 127.0.0.1 >nul
findstr /c:"mCurrentFocus" sf_w.txt | findstr /c:"hotelkms" >nul
if errorlevel 1 goto :eof
> sf_hp.xml echo ^<?xml version='1.0' encoding='utf-8' standalone='yes' ?^>
>> sf_hp.xml echo ^<map^>^<string name="room"^>%ROOM%^</string^>^<string name="wifi_ssid"^>%WSSID%^</string^>^<string name="wifi_pass"^>%WPASS%^</string^>^</map^>
%A% -s %ID% push sf_hp.xml /data/local/tmp/sf_hp.xml >nul 2>&1
%A% -s %ID% shell am force-stop ru.hotelkms.tv
%A% -s %ID% shell "run-as ru.hotelkms.tv sh -c 'cp /data/local/tmp/sf_hp.xml shared_prefs/hotel_tv.xml'"
%A% -s %ID% shell rm /data/local/tmp/sf_hp.xml
%A% -s %ID% shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
(echo city ssidfix room %ROOM% %date% %time% zapisano & %A% -s %ID% shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | grep -e name=.room -e wifi_ssid") > sf_out.txt 2>&1
echo x> sf_done_%ROOM%.txt
del sf_hp.xml >nul 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@sf_out.txt" "%F%"
endlocal
goto :eof
