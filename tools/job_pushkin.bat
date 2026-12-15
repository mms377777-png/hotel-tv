@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 55
rem v55 (15.12.2026, podchat "Zamki", "da" bossa): VERNUT yarlyki Lock Commander iz C:\hoteltv\_arhiv_LC (karty poka v LC). Zhurnal "Pushkin;zamki_hidelc".
cd /d C:\hoteltv
curl -sfL -o zamki_hidelc.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_hidelc.ps1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_hidelc.ps1 Pushkin restore'"
goto :eof
