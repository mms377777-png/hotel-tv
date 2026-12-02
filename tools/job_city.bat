@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 55
rem v55 (02.12.2026): tolko chtenie - po kazhdomu avtorizovannomu TV Siti (odin raz na IP): komnata i wifi_ssid (pusto/net). Parol ne pechataem.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city ssid-audit %date% %time% > sa.txt
%A% devices > dv.txt 2>&1
set "SEEN="
for /f "tokens=1,2" %%a in (dv.txt) do if "%%b"=="device" (
  for /f "delims=:" %%i in ("%%a") do (
    echo !SEEN! | findstr /c:"[%%i]" >nul
    if errorlevel 1 (
      set "SEEN=!SEEN![%%i]"
      echo ===== %%a >> sa.txt
      %A% -s %%a shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | grep -e name=.room -e wifi_ssid" >> sa.txt 2>&1
    )
  )
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@sa.txt" "%F%"
endlocal
goto :eof
