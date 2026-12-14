@echo off
rem Komanda dlya stoyki Pushkina. Menyaetsya - vypolnyaetsya odin raz. Versiya: 51
rem v51 (15.12.2026, podchat "Zamki"): Pushkin - administrator, UAC bez zaprosa (ConsentPromptBehaviorAdmin=0) - zapuskaem zamki_rdpdlg.ps1 s povysheniem: RedirectionWarningDialogVersion=1 (porty RDP dlya enkodera). Zhurnal "Pushkin;zamki_rdpdlg". TV ne trogaet.
cd /d C:\hoteltv
curl -sfL -o zamki_rdpdlg.ps1 https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/zamki_rdpdlg.ps1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\hoteltv\zamki_rdpdlg.ps1 Pushkin'"
goto :eof
