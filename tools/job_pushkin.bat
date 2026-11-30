@echo off
rem Komanda dlya TV Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 40
rem v40 (30.11.2026): TV 313 (sn ...923349) - tolko chtenie: vidna li v seti, kakaya set, chto otvechaet; perezapusk nashego prilozheniya TOLKO esli ono na glavnom ekrane (gost ne smotrit)
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "SN="
(
echo pushkin 313 diag3 %date% %time%
echo --- mdns:
%A% mdns services
echo --- ping 192.168.1.119:
ping -n 2 -w 1000 192.168.1.119
for /f "tokens=1,2,3" %%a in ('%A% mdns services ^| findstr "00923349 _adb-tls-connect"') do (
  %A% connect %%c
)
%A% connect 192.168.1.119:5555
%A% devices
) > d313.txt 2>&1
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" if not defined SN (
  set "PSN="
  for /f %%s in ('%A% -s %%a shell getprop ro.serialno') do set "PSN=%%s"
  if "!PSN!"=="G95DVB0CHOD00923349" set "SN=%%a"
)
(
echo SN=!SN!
if defined SN (
%A% -s !SN! shell "dumpsys wifi | grep -E 'mWifiInfo|SSID' | head -3"
%A% -s !SN! shell "ip -4 addr show wlan0 | grep inet"
%A% -s !SN! shell "ping -c 2 -W 2 8.8.8.8 | tail -2"
%A% -s !SN! shell "dumpsys window | grep -E 'mCurrentFocus' | head -2" > f313.txt 2>&1
type f313.txt
%A% -s !SN! shell "dumpsys power | grep -E 'mWakefulness'"
%A% -s !SN! shell "logcat -d -t 600 | grep -iE 'hotelkms|AndroidRuntime|FATAL|ANR|PlaybackException|ERROR_CODE' | tail -25"
findstr /c:"hotelkms" f313.txt >nul && (
echo --- restart nashego prilozheniya
%A% -s !SN! shell am force-stop ru.hotelkms.tv
%A% -s !SN! shell monkey -p ru.hotelkms.tv -c android.intent.category.LAUNCHER 1
) || echo --- ne perezapuskayu: gost v drugom prilozhenii
)
) >> d313.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@d313.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
