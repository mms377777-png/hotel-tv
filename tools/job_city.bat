@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 51
rem v51 (02.12.2026): tolko chtenie - TV 4 (.10) i TV 5 (.249): avtorizaciya, nastroyki (parol i imya gostya zamaskirovany), q5_done, fokus ekrana.
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city tv4-tv5 %date% %time% & if exist q5_done.txt (echo q5_done=da) else (echo q5_done=net)) > s45.txt
start "" /b cmd /c "%A% devices > nd.txt 2>&1"
ping -n 6 127.0.0.1 >nul
type nd.txt >> s45.txt
for %%i in (10 249) do (
  echo ===== .%%i >> s45.txt
  findstr /c:"192.168.0.%%i:5555" nd.txt | findstr /c:"device" | findstr /v /c:"unauthorized" >nul && (
    %A% -s 192.168.0.%%i:5555 shell "run-as ru.hotelkms.tv cat shared_prefs/hotel_tv.xml | sed -e 's/wifi_pass.>[^<]*/PASS_MASKED/' -e 's/guest_name.>[^<]*/guest_name_MASKED/'" >> s45.txt 2>&1
    %A% -s 192.168.0.%%i:5555 shell "dumpsys window | grep mCurrentFocus" >> s45.txt 2>&1
  ) || echo ne avtorizovan >> s45.txt
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@s45.txt" "%F%"
endlocal
goto :eof
