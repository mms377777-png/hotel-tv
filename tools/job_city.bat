@echo off
rem Komanda dlya stoyki Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 77
rem v77 (16.12.2026, podchat "Telefon"): dostavka vygruzok messendzherov (Reader) v bota: zadacha Windows ReaderPush kazhdye 30 min -> reader_push.bat city (shlet Downloads\reader v Pomoshnik, a=reader). TV ne trogaet.
rem v76 (14.12.2026, "Zamki") uzhe vypolnena.
cd /d C:\hoteltv
curl -sfL -o reader_push.bat https://raw.githubusercontent.com/mms377777-png/hotel-tv/main/tools/reader_push.bat
schtasks /create /f /sc minute /mo 30 /tn ReaderPush /tr "conhost.exe --headless C:\hoteltv\reader_push.bat city"
start "hoteltv-readerpush" /min cmd /c "C:\hoteltv\reader_push.bat city"
goto :eof
