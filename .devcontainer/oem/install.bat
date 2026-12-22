@echo off
rem Hyper-V Cloud: installs the Hyper AI helper so your app can control this PC.
mkdir C:\HyperV 2>nul
copy /y C:\OEM\pcid.txt C:\HyperV\pcid.txt >nul
copy /y C:\OEM\agent.ps1 C:\HyperV\agent.ps1 >nul
copy /y C:\OEM\agent.vbs "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\HyperVAgent.vbs" >nul
exit /b 0
