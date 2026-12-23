@echo off
rem Hyper-V Cloud: installs the Hyper AI helper so your app can control this PC.
mkdir C:\HyperV 2>nul
copy /y C:\OEM\pcid.txt C:\HyperV\pcid.txt >nul
copy /y C:\OEM\agent.ps1 C:\HyperV\agent.ps1 >nul
rem Helper runs as SYSTEM at every start, signed in or not
schtasks /create /tn "HyperV Agent" /sc onstart /ru SYSTEM /rl highest /f /tr "powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\HyperV\agent.ps1" >nul
echo 2>C:\HyperV\agv.txt
schtasks /run /tn "HyperV Agent" >nul
rem Same look and clock as the original Hyper-V PC: Tehran time, correct clock sync, full animations
copy /y C:\OEM\tweaks.ps1 C:\HyperV\tweaks.ps1 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File C:\HyperV\tweaks.ps1 >nul 2>&1
exit /b 0
