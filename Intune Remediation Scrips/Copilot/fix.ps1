<#
.SYNOPSIS
    Hides the Windows Copilot button from the taskbar by modifying registry settings.

.DESCRIPTION
    This script is part of an Intune Remediation Script pair that manages the Windows Copilot button visibility.
    It sets or creates the necessary registry key to hide the Copilot button from the Windows taskbar.
    This script runs when the corresponding Detection.ps1 script identifies non-compliance.

.NOTES
    Version: 1.0
    Created: September 23, 2025
    Use with corresponding Detection.ps1 script in Intune Remediation
#>

# Registry path and value name for the Copilot button setting
$regKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
$regValue = "ShowCopilotButton"

# Check if the registry key exists
if (Test-Path -Path "$regKey") {
    try {
        # Get the current property value
        $currentValue = Get-ItemPropertyValue -Path $regKey -Name $regValue
        # If the value is not 0 (hidden), set it to 0
        if ($currentValue -ne 0) {
            Set-ItemProperty -Path $regKey -Name $regValue -Value 0
            Write-Output "Successfully set Copilot button to hidden state"
        } else {
            Write-Output "Copilot button already hidden"
        }
    } catch {
        # If the property doesn't exist, create it
        New-ItemProperty -Path $regKey -Name $regValue -Value 0 -PropertyType DWORD
        Write-Output "Created new registry value to hide Copilot button"
    }
} else {
    # If the key path doesn't exist, create it and set the value
    New-Item -Path $regKey -Force | Out-Null
    New-ItemProperty -Path $regKey -Name $regValue -Value 0 -PropertyType DWORD
    Write-Output "Created new registry key and set Copilot button to hidden state"
}