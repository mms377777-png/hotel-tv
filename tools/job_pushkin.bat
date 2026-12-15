@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 56
rem v56 (15.12.2026, podchat "Zamki"): otmena v55 - snachala proba kart iz 1S; yarlyki LC ostayutsya v arhive (esli v55 uspel - pryachem snova). Zhurnal "Pushkin;zamki_hidelc".
cd /d C:\hoteltv
curl -sfL -o zamki_hidelc.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_hidelc.ps1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_hidelc.ps1 Pushkin'"
goto :eof
