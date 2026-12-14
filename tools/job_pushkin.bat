@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 50
rem v50 (v49 - oshibka kodirovki) (15.12.2026, podchat "Zamki"): v48 ne smog HKLM (net prav). Proverka: v Administratorah li Pushkin; proba HKCU-politiki RDP -> zhurnal "Pushkin;zamki_adm". TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_adm.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_adm.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_adm.ps1 Pushkin
goto :eof
