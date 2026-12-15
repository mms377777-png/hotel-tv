@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 53
rem v53 (15.12.2026, podchat "Zamki", "da" Mihaila): zakryt Lock Commander, yarlyki LC v C:\hoteltv\_arhiv_LC (vernut: zamki_hidelc.ps1 Pushkin restore). Zhurnal "Pushkin;zamki_hidelc". TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_hidelc.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_hidelc.ps1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_hidelc.ps1 Pushkin'"
goto :eof
