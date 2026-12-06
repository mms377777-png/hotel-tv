@echo off
rem netspeed.bat (06.12.2026, Siti): zamer kanala na kompyutere stojki (po slovu Mihaila 2822): skorost zagruzki 3 raza + ping do routera i interneta s poterjami. Tolko chtenie, bez RuDesktop i bez vliyaniya na rabotu administratora.
cd /d C:\hoteltv
> ns_o.txt echo Siti,netspeed,%date% %time%
for %%i in (1 2 3) do (
 curl -s -o nul -m 40 -w "dl%%i bytes=%%{size_download} speed_Bps=%%{speed_download} time=%%{time_total}\n" "https://speed.cloudflare.com/__down?bytes=25000000" >> ns_o.txt
)
echo ping router 192.168.0.1: >> ns_o.txt
ping -n 20 192.168.0.1 | findstr /i "% ms" >> ns_o.txt
echo ping 8.8.8.8: >> ns_o.txt
ping -n 20 8.8.8.8 | findstr /i "% ms" >> ns_o.txt
curl -s -o nul -m 30 --data-urlencode "entry.1026545154@ns_o.txt" "https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
goto :eof
