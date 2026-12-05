@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 59
rem v59 (05.12.2026): tolko chtenie - TV 14 (.2) "ne rabotaet": ping, avtorizaciya, ekran/fokus, son, protsess prilozheniya, versiya, oshibki.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city tv14 %date% %time% & ping -n 2 -w 800 192.168.0.2 | findstr /i "TTL") > t14.txt 2>&1
%A% devices > dv.txt 2>&1
findstr /c:"192.168.0.2" dv.txt >> t14.txt
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0.2:" dv.txt') do if "%%b"=="device" set "ID=%%a"
echo ID=!ID! >> t14.txt
if defined ID (
  %A% -s !ID! shell "dumpsys window | grep -e mCurrentFocus -e mScreenOn -e mDreamingLockscreen" >> t14.txt 2>&1
  %A% -s !ID! shell "dumpsys power | grep -e mWakefulness= -e Display" >> t14.txt 2>&1
  %A% -s !ID! shell "pidof ru.hotelkms.tv" >> t14.txt 2>&1
  %A% -s !ID! shell "dumpsys package ru.hotelkms.tv | grep versionName" >> t14.txt 2>&1
  %A% -s !ID! shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | grep -e name=.room -e wifi_ssid -e last_auto" >> t14.txt 2>&1
  %A% -s !ID! shell "logcat -d -t 300 | grep -e FATAL -e AndroidRuntime -e ANR | tail -8" >> t14.txt 2>&1
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t14.txt" "%F%"
endlocal
goto :eof
