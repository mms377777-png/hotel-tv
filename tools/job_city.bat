@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 54
rem v54 (02.12.2026): tolko chtenie - nastroyki TV 5 (.249) cherez lyuboe rabochee podklyuchenie (parol i imya gostya zamaskirovany).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv5-prefs %date% %time% > p5.txt
%A% devices > dv.txt 2>&1
type dv.txt >> p5.txt
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0.249" dv.txt') do if "%%b"=="device" set "ID=%%a"
echo ID=!ID! >> p5.txt
if defined ID %A% -s !ID! shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed -e 's/wifi_pass.>[^<]*/PASS_MASKED/' -e 's/guest_name.>[^<]*/guest_name_MASKED/'" >> p5.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@p5.txt" "%F%"
endlocal
goto :eof
