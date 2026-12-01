@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 30
rem v30 (01.12.2026): tolko chtenie - po kazhdomu podklyuchennomu TV: seriynik, nomer (rooms_sn), versiya prilozheniya, nastroyki (parol zamaskirovan). Zadacha: TV 5 bez QR Wi-Fi.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo city qr-audit %date% %time%
%A% devices
if exist rooms_sn.txt type rooms_sn.txt
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
  echo ===== %%a
  %A% -s %%a shell getprop ro.serialno
  %A% -s %%a shell "dumpsys package ru.hotelkms.tv | grep versionName"
  %A% -s %%a shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed 's/wifi_pass.>[^<]*/PASS_MASKED/'"
)
echo ===== END
) > qa.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@qa.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
