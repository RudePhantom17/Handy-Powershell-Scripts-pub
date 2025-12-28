Stop-Service clipsvc -Force
& rundll32 clipc.dll,ClipCleanUpState 
Start-Service clipsvc
Get-ScheduledTask -TaskPath \Microsoft\Windows\Subscription\ | Enable-ScheduledTask
Get-ScheduledTask -TaskPath \Microsoft\Windows\Subscription\ -TaskName EnableLicenseAcquisition | Start-ScheduledTask