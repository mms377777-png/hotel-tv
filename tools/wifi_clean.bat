@echo off
setlocal enabledelayedexpansion
rem wifi_clean.bat (30.11.2026): zabyvaet na TV vse sohranennye Wi-Fi seti krome Pushkin_TV. Odin raz na TV (metka wc_done_<sn>.txt).
rem Uslovie: TV sejchas podklyuchen k Pushkin_TV i eta set sohranena. Nichego ne perezagruzhaet. ONLY - seriynik pervogo etapa (pustoy = vse TV).
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "ONLY=G95DVB0CHOD00699114"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
for /f "skip=1 tokens=1,2" %%a in ('%A% devices') do if "%%b"=="device" (
  set "PSN="
  for /f %%s in ('%A% -s %%a shell getprop ro.serialno') do set "PSN=%%s"
  set "GO=1"
  if defined ONLY if not "!PSN!"=="%ONLY%" set "GO="
  if exist wc_done_!PSN!.txt set "GO="
  if defined PSN if defined GO (
    %A% -s %%a shell "dumpsys wifi | grep -m1 'mWifiInfo'" > wc_i.txt 2>&1
    %A% -s %%a shell cmd wifi list-networks > wc_l.txt 2>&1
    findstr /c:"SSID: \"Pushkin_TV\"" wc_i.txt >nul && findstr /c:"Pushkin_TV" wc_l.txt >nul && (
      (
      echo wifi-clean !PSN! %date% %time%
      echo do:
      type wc_l.txt
      for /f "tokens=1" %%i in ('findstr /r "^[0-9]" wc_l.txt ^| findstr /v /c:"Pushkin_TV"') do (
        echo zabyl id %%i
        %A% -s %%a shell cmd wifi forget-network %%i
      )
      echo posle:
      %A% -s %%a shell cmd wifi list-networks
      %A% -s %%a shell "dumpsys wifi | grep -m1 'mWifiInfo'"
      %A% -s %%a shell "ping -c 2 -W 2 8.8.8.8 | tail -2"
      ) > wc_out.txt 2>&1
      echo x> wc_done_!PSN!.txt
      curl -s -o nul --data-urlencode "entry.1026545154@wc_out.txt" "!F!"
    )
  )
)
endlocal
goto :eof
