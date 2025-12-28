$errorActionPreference = 'SilentlyContinue'

#Load users registry hive
New-PSDrive -PSProvider Registry -Name HKU -Root HKEY_USERS | Out-Null

#Get logged on user's SID
$userName = (Get-WmiObject -Class Win32_ComputerSystem | Select-Object UserName).UserName
$userSID = (New-Object System.Security.Principal.NTAccount($userName)).Translate([System.Security.Principal.SecurityIdentifier]).Value
$regPath = "HKU:\$userSID\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Management.Clients.IntuneManagementExtension"

#Get the registry property
$enabled = Get-ItemProperty -Path $regPath | Select-Object -ExpandProperty "Enabled"
$urgent = Get-ItemProperty -Path $regPath | Select-Object -ExpandProperty "AllowUrgentNotifications"

if($enabled -eq 0 -or $urgent -ne 1)
{
    Write-Host "Notifications disabled - running remediation..."
    Exit 1
}
else
{
    Write-Host "Notifications enabled"
    Exit 0
}