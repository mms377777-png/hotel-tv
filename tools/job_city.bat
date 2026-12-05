@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 64
rem v64 (05.12.2026): TV 14 (.2) - proverka TCP-portov s stoyki (PowerShell), sravnenie s sosednim TV 13 (.58), arp. Tolko chtenie.
setlocal
cd /d C:\hoteltv
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-tcp %date% %time% > t14.txt
for %%i in (192.168.0.2 192.168.0.58) do (
 echo --- %%i >> t14.txt
 arp -a %%i | findstr /i "%%i" >> t14.txt
 ping -n 2 -w 800 %%i | findstr /i "TTL" >> t14.txt
 powershell -NoProfile -Command "foreach($p in 5555,8008,8009,9000,7000){$c=New-Object Net.Sockets.TcpClient;$r=$c.BeginConnect('%%i',$p,$null,$null);$ok=$r.AsyncWaitHandle.WaitOne(2000);if($ok -and $c.Connected){'port '+$p+' OPEN'}else{'port '+$p+' closed/timeout'};$c.Close()}" >> t14.txt
)
echo --- arp stoyki >> t14.txt
arp -a | findstr /c:"192.168.0.2 " /c:"192.168.0.1 " >> t14.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@t14.txt" "%F%"
endlocal
goto :eof
