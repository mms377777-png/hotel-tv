@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 65
rem v65 (05.12.2026): TV 14 (.2) vs rabotayushchiy TV (.22 resepshen): ping i TCP-porty, kazhdyj v svoj fajl. Tolko chtenie.
setlocal
cd /d C:\hoteltv
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city tv14-tcp2 %date% %time% > u14.txt
for %%i in (2 22) do (
 echo --- .%%i >> u14.txt
 ping -n 2 -w 800 192.168.0.%%i | findstr /i "TTL" >> u14.txt
 powershell -NoProfile -Command "$o='';foreach($p in 5555,8008,8009,9000){$c=New-Object Net.Sockets.TcpClient;$r=$c.BeginConnect('192.168.0.%%i',$p,$null,$null);$ok=$r.AsyncWaitHandle.WaitOne(2500);if($ok -and $c.Connected){$o+=''+$p+'=OPEN '}else{$o+=''+$p+'=no '};$c.Close()};$o" >> u14.txt
)
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@u14.txt" "%F%"
endlocal
goto :eof
