@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 44
rem v44 (14.12.2026, podchat "Zamki"): opis' programmy elektronnyh zamkov i enkodera (tolko chtenie) -> zhurnal "Pushkin;zamki".
rem TV ne trogaet. Zapusk bez ozhidaniya (PowerShell na stoyke mozhet zavisat').
cd /d C:\hoteltv
curl -sfL -o zamki_inv.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_inv.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_inv.ps1 Pushkin
goto :eof
