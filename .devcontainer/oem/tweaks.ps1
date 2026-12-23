# Hyper-V Cloud PC: Tehran time zone + animations, applied at every boot and sign-in
$ErrorActionPreference = 'SilentlyContinue'
New-Item -ItemType Directory -Force C:\HyperV | Out-Null
$s = @'
$ErrorActionPreference = 'SilentlyContinue'
tzutil /s "Iran Standard Time"
$d = 'HKCU:\Control Panel\Desktop'
Set-ItemProperty $d UserPreferencesMask ([byte[]](0x9E,0x3E,0x07,0x80,0x12,0x00,0x00,0x00))
Set-ItemProperty "$d\WindowMetrics" MinAnimate '1'
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' TaskbarAnimations 1 -Type DWord
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' VisualFXSetting 1 -Type DWord
Add-Type -Namespace W -Name S -MemberDefinition '[DllImport("user32.dll")] public static extern bool SystemParametersInfo(int a,int b,int c,int d);[DllImport("user32.dll")] public static extern bool SystemParametersInfo(int a,int b,int[] c,int d);'
[W.S]::SystemParametersInfo(0x1043,0,1,3) | Out-Null   # client area animation on
[W.S]::SystemParametersInfo(0x1003,0,1,3) | Out-Null   # menu animation on
[W.S]::SystemParametersInfo(0x1013,0,1,3) | Out-Null   # selection fade
[W.S]::SystemParametersInfo(0x0049,0,(,[int[]](8,1)),3) | Out-Null  # minimize/maximize animation
'@
Set-Content C:\HyperV\login.ps1 $s -Encoding UTF8
# Hardware clock is UTC
reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f | Out-Null
# Time zone: Tehran, never automatic
Set-Service tzautoupdate -StartupType Disabled; Stop-Service tzautoupdate -Force
tzutil /s "Iran Standard Time"
$a = New-ScheduledTaskAction -Execute powershell.exe -Argument '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\HyperV\login.ps1'
$b = @'
$ErrorActionPreference = 'SilentlyContinue'
tzutil /s "Iran Standard Time"
Set-Service w32time -StartupType Automatic; Start-Service w32time
w32tm /config /manualpeerlist:"time.windows.com,0x9 pool.ntp.org,0x9" /syncfromflags:manual /update | Out-Null
for($i=0;$i -lt 10;$i++){ w32tm /resync /force | Out-Null; if($LASTEXITCODE -eq 0){break}; Start-Sleep 15 }
'@
Set-Content C:\HyperV\boot.ps1 $b -Encoding UTF8
Register-ScheduledTask -TaskName 'HyperV Tehran time' -Action (New-ScheduledTaskAction -Execute powershell.exe -Argument '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\HyperV\boot.ps1') -Trigger (New-ScheduledTaskTrigger -AtStartup) -User SYSTEM -RunLevel Highest -Force | Out-Null
& powershell -NoProfile -ExecutionPolicy Bypass -File C:\HyperV\boot.ps1
Register-ScheduledTask -TaskName 'HyperV animations' -Action $a -Trigger (New-ScheduledTaskTrigger -AtLogOn) -RunLevel Highest -Force | Out-Null
& powershell -NoProfile -ExecutionPolicy Bypass -File C:\HyperV\login.ps1
Write-Host ("DONE2  TZ=" + (tzutil /g) + "  NOW=" + (Get-Date -Format "yyyy-MM-dd HH:mm") + "  tasks=" + ((Get-ScheduledTask -TaskName 'HyperV*').TaskName -join ','))
# Your name on the sign-in screen (from your GitHub name)
$o = (Get-Content C:\OEM\owner.txt -Encoding UTF8 -ErrorAction SilentlyContinue | Select-Object -First 1)
$un = 'User'; if (Test-Path C:\OEM\user.txt) { $t = (Get-Content C:\OEM\user.txt -Raw).Trim(); if ($t) { $un = $t } }
if ($o) { Set-LocalUser -Name $un -FullName $o }
# Short passwords stay safe: lock out after 10 wrong tries for 10 minutes
net accounts /lockoutthreshold:10 /lockoutduration:10 /lockoutwindow:10 | Out-Null
