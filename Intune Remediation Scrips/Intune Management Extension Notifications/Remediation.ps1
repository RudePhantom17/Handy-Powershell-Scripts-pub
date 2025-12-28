$errorActionPreference = 'SilentlyContinue'

#Load users registry hive
New-PSDrive -PSProvider Registry -Name HKU -Root HKEY_USERS | Out-Null

#Get logged on user's SID
$userName = (Get-WmiObject -Class Win32_ComputerSystem | Select-Object UserName).UserName
$userSID = (New-Object System.Security.Principal.NTAccount($userName)).Translate([System.Security.Principal.SecurityIdentifier]).Value
$regPath = "HKU:\$userSID\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Management.Clients.IntuneManagementExtension"

#Set the registry properties
Remove-ItemProperty -Path $regPath -Name "Enabled" -Force
New-ItemProperty -Path $regPath -Name "AllowUrgentNotifications" -Value 1 -Force
Write-Host "Registry values updated."