# Active Directory
Import-Module ActiveDirectory

# Arrays for the script
$Domain = Read-Host "Enter your Domain"
$ADuser = Read-Host "who is the user?"
$Password = Read-Host "Enter a Password" | ConvertTo-SecureString -AsPlainText -Force
$Admin = Read-Host "Enter Admin Username"

#Run As Admin

#Process
Set-ADAccountPassword -Identity $ADuser -NewPassword $Password -Reset -Credential (Get-Credential -Credential  "$Domain\$Admin")