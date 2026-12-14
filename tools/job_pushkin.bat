@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 48
rem v48 (15.12.2026, podchat "Zamki"): RedirectionWarningDialogVersion=1 (staroe okno RDP, porty iz 1c.rdp) + opis avtozapuska Lock Commander -> zhurnal "Pushkin;zamki_rdpdlg".
rem TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_rdpdlg.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_rdpdlg.ps1
start "hoteltv-zamki" /min powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\hoteltv\zamki_rdpdlg.ps1 Pushkin
goto :eof
