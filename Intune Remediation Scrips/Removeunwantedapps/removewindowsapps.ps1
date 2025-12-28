<#
.SYNOPSIS
  <ScriptName: WindowsCleanup>
.DESCRIPTION
  <The script removes built-in windows app during device provisioning>
.OUTPUTS
  <Log file stored in C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\win32-WindowsCleanup.log>
.NOTES
  Version:        1.2
  Author:         Joymalya Basu Roy, Wojciech Maciejewski
  Creation Date:  22-03-2021
  Updated to 1.1: 22.06.2021 - correcting typo from "Microsft.windowscommunicationsapps" -> "Microsoft.windowscommunicationsapps" 
  Updated to 1.2: 19.12.2021 - adding Teams chat icon for Windows 11
#>

# Logging Preparation

$AppName = "WindowsCleanup"
$Log_FileName = "win32-$AppName.log"
$Log_Path = "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\"
$TestPath = "$Log_Path\$Log_Filename"
$BreakingLine="- - "*10
$SubBreakingLine=". . "*10
$SectionLine="* * "*10

If(!(Test-Path $TestPath))
{
New-Item -Path $Log_Path -Name $Log_FileName -ItemType "File" -Force
}

function Write-Log {
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Message
    )
$timestamp = Get-Date -Format "dddd MM/dd/yyyy HH:mm:ss"
Add-Content -Path $TestPath -Value "$timestamp : $Message"
}

# Start logging [Same file will be used for IME detection]

Write-Log "Begin processing app removal..."
Write-Log $SectionLine

# STEP: Remove built-in Windows packages

Write-Log "Start - Remove built-in Windows packages"
Write-Log $SubBreakingLine


$builtinappstoremove = @(
"Microsoft.SkypeApp"
"Microsoft.XboxSpeechToTextOverlay"
"Microsoft.XboxGamingOverlay"
"Microsoft.XboxGameOverlay"
"Microsoft.WindowsFeedbackHub"
"Microsoft.Wallet"
"Microsoft.MicrosoftSolitaireCollection"
"Microsoft.MicrosoftOfficeHub"
"Microsoft.XboxApp"
"Microsoft.Office.OneNote"
"Microsoft.WindowsAlarms"
"Microsoft.MicrosoftEdgeDevToolsClient"
"Microsoft.EdgeDevtoolsPlugin"
"MicrosoftTeams"
"Microsoft.Xbox.TCUI"
"Microsoft.XboxGameOverlay"
"Microsoft.XboxIdentityProvider"
"Microsoft.XboxSpeechToTextOverlay"
"Microsoft.Windows.DevHome"
"Microsoft.OutlookForWindows"
"Microsoft.GamingApp"
"Microsoft.XboxGameCallableUI"
)

foreach ($app in $builtinappstoremove) {
    Write-Log "Attempting to remove $app"
    Get-AppxPackage -Name $app -AllUsers | Remove-AppxPackage
    Get-AppXProvisionedPackage -Online | Where {$_.DisplayName -eq "$app"} | Remove-AppxProvisionedPackage -Online
    Write-Log "Removed $app"
    Write-Log $SubBreakingLine
}

Write-Log "END - All specified built-in apps were removed succesfully"
Write-Log $BreakingLine