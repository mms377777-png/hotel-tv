@echo off
setlocal enabledelayedexpansion
rem q5fix.bat (02.12.2026): TV 5 Siti (.249) - zapisat komnatu 5 + Wi-Fi (WSSID/WPASS iz wifi.cmd) v nastroyki, chtoby pokazyvalsya QR. Tolko kogda na ekrane nashe prilozhenie. Odin raz (metka q5_done.txt). Parol ne pechataetsya.
cd /d C:\hoteltv
if exist q5_done.txt goto :eof
if exist wifi.cmd call wifi.cmd
if not defined WSSID goto :eof
set "A=platform-tools\adb.exe"
set "D=192.168.0.249:5555"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
%A% devices | findstr /c:"%D%" | findstr /c:"device " >nul
if errorlevel 1 goto :eof
del w5.txt >nul 2>&1
start "" /b cmd /c "%A% -s %D% shell dumpsys window > w5.txt 2>&1"
ping -n 9 127.0.0.1 >nul
findstr /c:"mCurrentFocus" w5.txt | findstr /c:"hotelkms" >nul
if errorlevel 1 goto :eof
> hp5.xml echo ^<?xml version='1.0' encoding='utf-8' standalone='yes' ?^>
>> hp5.xml echo ^<map^>^<string name="room"^>5^</string^>^<string name="wifi_ssid"^>%WSSID%^</string^>^<string name="wifi_pass"^>%WPASS%^</string^>^</map^>
%A% -s %D% push hp5.xml /data/local/tmp/hp5.xml >nul 2>&1
%A% -s %D% shell am force-stop ru.hotelkms.tv
%A% -s %D% shell "run-as ru.hotelkms.tv sh -c 'cp /data/local/tmp/hp5.xml shared_prefs/hotel_tv.xml'"
%A% -s %D% shell rm /data/local/tmp/hp5.xml
%A% -s %D% shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
(echo city tv5-qr-fix %date% %time% zapisano & %A% -s %D% shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed 's/wifi_pass.>[^<]*/PASS_MASKED/'") > q5.txt 2>&1
echo x> q5_done.txt
del hp5.xml >nul 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@q5.txt" "%F%"
endlocal
goto :eof
