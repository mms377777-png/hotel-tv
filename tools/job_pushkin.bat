@echo off
rem Komanda dlya TV Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 42
rem v42 (30.11.2026): ETAP 1 - tolko TV 308 (sn ...699114): zabyt vse sohranennye seti krome Pushkin_TV, esli on podklyuchen k Pushkin_TV. Nichego ne perezagruzhaet.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
(
echo pushkin wifi-clean etap1 %date% %time%
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
  set "PSN="
  for /f %%s in ('%A% -s %%a shell getprop ro.serialno') do set "PSN=%%s"
  if "!PSN!"=="G95DVB0CHOD00699114" (
    echo ===== !PSN!
    %A% -s %%a shell "dumpsys wifi | grep -m1 'mWifiInfo'" > wc_i.txt 2>&1
    %A% -s %%a shell cmd wifi list-networks > wc_l.txt 2>&1
    findstr /c:"SSID: \"Pushkin_TV\"" wc_i.txt >nul && findstr /c:"Pushkin_TV" wc_l.txt >nul && (
      echo uslovie ok: podklyuchen k Pushkin_TV
      type wc_l.txt
      for /f "tokens=1" %%i in ('findstr /r "^[0-9]" wc_l.txt ^| findstr /v /c:"Pushkin_TV"') do (
        echo zabyvayu set id %%i
        %A% -s %%a shell cmd wifi forget-network %%i
      )
      echo --- posle:
      %A% -s %%a shell cmd wifi list-networks
      %A% -s %%a shell "dumpsys wifi | grep -m1 'mWifiInfo'"
      %A% -s %%a shell "ping -c 2 -W 2 8.8.8.8 | tail -2"
    ) || echo uslovie NE vypolneno - nichego ne menyal
  )
)
echo ===== END
) > wc.txt 2>&1
curl -s -o nul --data-urlencode "entry.1026545154@wc.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
endlocal
goto :eof
