<# 
.INFORMATION 
   Description:	Script to Help Detect and and apply missing Windows updates
   Author:	Kane Walsh & Jordan Goodman
   Version:	1.0
   Date:	12/09/2024 
   Requires:	Windows PowerShell Module Windows updates
.VERSION
  12/09/2024 - First Draft


#> 

# Modules

Install-Module PSWindowsUpdate -Force
Import-Module PSWindowsUpdate

# var

$updatelist = Get-WUList -MicrosoftUpdate
$path = "c:\Scripts"
$Noupdates = "No updates needed"
$updatesneeded = "Updates needed"

#Script

If(!(test-path -PathType container $path))
{
      New-Item -ItemType Directory -Path $path
}

if ($updatelist -eq $null) {
    Write-Host $Noupdates
}
else {
    Write-Host $updatesneeded
    $updatelist
    Install-WindowsUpdate -AcceptAll -Install -IgnoreReboot | Out-File "c:\Scripts\$(get-date -f yyyy-MM-dd)-WindowsUpdate.log"
}

Remove-Module PSWindowsUpdate