@echo off
rem Komanda dlya TV Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 41
rem v41 (30.11.2026): tolko chtenie - po kazhdomu podklyuchennomu TV: seriynik, IP, tekushchaya set, spisok sohranennyh setey (bez parolei). Nichego ne menyaet.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo pushkin wifi-audit %date% %time%
%A% devices
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
  echo ===== %%a
  %A% -s %%a shell getprop ro.serialno
  %A% -s %%a shell "ip -4 addr show wlan0 | grep inet"
  %A% -s %%a shell "dumpsys wifi | grep -m1 'mWifiInfo'"
  %A% -s %%a shell cmd wifi list-networks
  %A% -s %%a shell "settings get global wifi_watchdog_on"
)
echo ===== END
) > wa.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@wa.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
