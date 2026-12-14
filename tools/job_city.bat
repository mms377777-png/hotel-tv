@echo off
rem Komanda dlya stoyki Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 76
rem v76 (14.12.2026, podchat "Zamki"): korotkaya opis' USB/portov i papki drayverov na rabochem stole (tolko chtenie) -> zhurnal "City;zamki_usb".
rem TV ne trogaet. Poslednyaya komanda TV - v74 (tvtable, 06.12), uzhe vypolnena.
cd /d C:\hoteltv
curl -sfL -o zamki_usb.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_usb.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_usb.ps1 City
goto :eof
