@echo off
rem Komanda dlya TV Siti Centra. Menyaetsya - vypolnyaetsya odin raz. Versiya: 66
rem v66 (06.12.2026): TV resepshena (.22) i TV 14 (.2): ping, TCP-porty, adb devices. Tolko chtenie.
setlocal
cd /d C:\hoteltv
set "A=platform-tools\adb.exe"
set "F=https://docs.google.com/forms/d/e/1FAIpQLSfXzkDXmGLQtI09w-_gq9A0RSOpuXFn2ERCkWprVoqvEYPPQw/formResponse"
echo city rec-diag %date% %time% > r22.txt
for %%i in (22 2) do (
 echo --- .%%i >> r22.txt
 ping -n 2 -w 800 192.168.0.%%i | findstr /i "TTL" >> r22.txt
 powershell -NoProfile -Command "$o='';foreach($p in 5555,8008,9000){$c=New-Object Net.Sockets.TcpClient;$r=$c.BeginConnect('192.168.0.%%i',$p,$null,$null);$ok=$r.AsyncWaitHandle.WaitOne(2500);if($ok -and $c.Connected){$o+=''+$p+'=OPEN '}else{$o+=''+$p+'=no '};$c.Close()};$o" >> r22.txt
)
start "" /b cmd /c "%A% devices > r22d.txt 2>&1"
ping -n 6 127.0.0.1 >nul
echo --- devices >> r22.txt
type r22d.txt >> r22.txt
curl -s --max-time 30 -o nul --data-urlencode "entry.1026545154@r22.txt" "%F%"
endlocal
goto :eof
