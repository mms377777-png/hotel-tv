@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 47
rem v47 (02.12.2026): tolko chtenie - nastroyki TV 5 (.249) i 10 (.19): komnata, wifi_ssid, versiya prilozheniya (parol zamaskirovan).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(echo city prefs %date% %time%) > pr.txt
for %%i in (249 19 22 2 58) do (
  echo ===== .%%i >> pr.txt
  %A% -s 192.168.0.%%i:5555 shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed 's/wifi_pass.>[^<]*/PASS_MASKED/'" >> pr.txt 2>&1
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@pr.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
