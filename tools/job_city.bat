@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 49
rem v49 (02.12.2026): TV 5 (.249) bez QR: v nastroykah wifi_ssid pust. Pishem komnatu+Wi-Fi (WSSID/WPASS iz wifi.cmd) i perezapuskaem nashe prilozhenie - TOLKO esli na ekrane nashe prilozhenie (gostya ne vybivaem). Parol ne pechataem.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "D=192.168.0.249:5555"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city tv5-qr %date% %time%) > q5.txt
start "" /b cmd /c "%A% -s %D% shell dumpsys window > w5.txt 2>&1"
ping -n 9 127.0.0.1 >nul
findstr /c:"mCurrentFocus" w5.txt | findstr /c:"hotelkms" >nul
if errorlevel 1 (
  echo naschego ekrana net - nichego ne menyal >> q5.txt
  findstr /c:"mCurrentFocus" w5.txt >> q5.txt
  goto :send
)
if not defined WSSID (echo WSSID ne zadan >> q5.txt & goto :send)
> hp5.xml echo ^<?xml version='1.0' encoding='utf-8' standalone='yes' ?^>
>> hp5.xml echo ^<map^>^<string name="room"^>5^</string^>^<string name="wifi_ssid"^>%WSSID%^</string^>^<string name="wifi_pass"^>%WPASS%^</string^>^</map^>
%A% -s %D% push hp5.xml /data/local/tmp/hp5.xml >nul 2>&1
%A% -s %D% shell am force-stop ru.hotelkms.tv
%A% -s %D% shell "run-as ru.hotelkms.tv sh -c 'cp /data/local/tmp/hp5.xml shared_prefs/hotel_tv.xml'"
%A% -s %D% shell rm /data/local/tmp/hp5.xml
%A% -s %D% shell am start -n ru.hotelkms.tv/.MainActivity >nul 2>&1
echo zapisano, prilozhenie perezapushcheno >> q5.txt
%A% -s %D% shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed 's/wifi_pass.>[^<]*/PASS_MASKED/'" >> q5.txt 2>&1
del hp5.xml >nul 2>&1
:send
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@q5.txt" "%F%"
endlocal
goto :eof
