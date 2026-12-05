@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 60
rem v60 (05.12.2026): TV 14 (.2) v seti (ping ok), no stoyka ne vidit po adb. Podklyuchaemsya (:5555 i TLS iz mdns), esli avtorizovan - perezapusk nashego prilozheniya (gost zhaluetsya "ne rabotaet"), status.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-fix %date% %time% > f14.txt
start "" /b cmd /c "%A% connect 192.168.0.2:5555 > f14c.txt 2>&1"
start "" /b cmd /c "%A% mdns services > f14m.txt 2>&1"
ping -n 9 127.0.0.1 >nul
type f14c.txt >> f14.txt
findstr /c:"192.168.0.2:" f14m.txt >> f14.txt
for /f "tokens=3" %%h in ('findstr /c:"_adb-tls-connect" f14m.txt ^| findstr /c:"192.168.0.2:"') do (
  start "" /b cmd /c "%A% connect %%h > f14t.txt 2>&1"
)
ping -n 8 127.0.0.1 >nul
if exist f14t.txt type f14t.txt >> f14.txt
%A% devices > dv.txt 2>&1
findstr /c:"192.168.0.2:" dv.txt >> f14.txt
set "ID="
for /f "tokens=1,2" %%a in ('findstr /c:"192.168.0.2:" dv.txt') do if "%%b"=="device" set "ID=%%a"
echo ID=!ID! >> f14.txt
if defined ID (
  %A% -s !ID! shell "dumpsys window | grep -e mCurrentFocus" >> f14.txt 2>&1
  %A% -s !ID! shell "pidof ru.hotelkms.tv" >> f14.txt 2>&1
  %A% -s !ID! shell am force-stop ru.hotelkms.tv
  %A% -s !ID! shell am start -n ru.hotelkms.tv/.MainActivity >> f14.txt 2>&1
  ping -n 8 127.0.0.1 >nul
  %A% -s !ID! shell "dumpsys window | grep -e mCurrentFocus" >> f14.txt 2>&1
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@f14.txt" "%F%"
endlocal
goto :eof
