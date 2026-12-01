@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 39
rem v39 (02.12.2026): TV pishut unauthorized/failed to authenticate - kluch adb stoyki ne tot. Ishchem gde lezhat kluchi adb, ot kakogo polzovatelya rabotaet zadacha HotelTV i adb. Tolko chtenie (sami kluchi ne pechataem).
setlocal enabledelayedexpansion
cd /d C:\hoteltv
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
(echo city keys1 %date% %time% & echo --- kto zapustil adb: & tasklist /v /fo list /fi "imagename eq adb.exe" | findstr /i "PID User") > k1.txt 2>&1
(echo --- zadacha HotelTV: & schtasks /query /tn HotelTV /v /fo list | findstr /i "User Run Last Next") >> k1.txt 2>&1
(echo --- ANDROID env: & set ANDROID) >> k1.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@k1.txt" "%F%"
(echo city keys2 %date% %time%) > k2.txt
for %%d in ("C:\Users\user\.android" "C:\Windows\System32\config\systemprofile\.android" "C:\Windows\SysWOW64\config\systemprofile\.android" "C:\hoteltv\.android" "C:\hoteltv\platform-tools\.android") do (echo --- %%~d >> k2.txt & dir /a /tc "%%~d" 2>&1 | findstr /i "adbkey adb_known .pb .pub Not nenaid" >> k2.txt)
dir /b /a C:\Users >> k2.txt 2>&1
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@k2.txt" "%F%"
endlocal
goto :eof
