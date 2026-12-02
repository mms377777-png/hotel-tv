@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 58
rem v57 (02.12.2026): tolko chtenie - po kazhdomu avtorizovannomu TV Siti (odin raz na IP): komnata, wifi_ssid, guest_name (X = imya est, imya ne pechataem), versiya prilozheniya.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city names-qr2 %date% %time% > nq.txt
%A% devices > dv.txt 2>&1
type dv.txt >> nq.txt
set "SEEN="
for /f "tokens=1,2" %%a in (dv.txt) do if "%%b"=="device" (
  for /f "delims=:" %%i in ("%%a") do (
    echo !SEEN! | findstr /c:"[%%i]" >nul
    if errorlevel 1 (
      set "SEEN=!SEEN![%%i]"
      echo ===== %%a >> nq.txt
      %A% -s %%a shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | grep -e name=.room -e wifi_ssid -e guest_name | sed -e '/guest_name/s/>[^<][^<]*</>X</'" >> nq.txt 2>&1
    )
  )
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@nq.txt" "%F%"
endlocal
goto :eof
