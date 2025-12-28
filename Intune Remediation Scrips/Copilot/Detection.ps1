<#
.SYNOPSIS
    Detects if the Windows Copilot button is visible in the taskbar.

.DESCRIPTION
    This script is part of an Intune Remediation Script pair that manages the Windows Copilot button visibility.
    It checks the registry key that controls the Copilot button visibility in the Windows taskbar.
    
    Exit codes:
    - 0: Compliant (Copilot button is hidden)
    - 1: Non-compliant (Copilot button is visible or registry key doesn't exist)

.NOTES
    Version: 1.0
    Created: September 23, 2025
    Use with corresponding fix.ps1 script in Intune Remediation
#>

# Registry path and value name for the Copilot button setting
$regKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
$regValue = "ShowCopilotButton"

# Check if the key/property value exists and is set to 0 (hidden)
if ((Test-Path -Path "$regKey") -and (Get-ItemPropertyValue -Path $regKey -Name $regValue) -eq 0) {
    # Compliant: Button is hidden
    exit 0
} else {
    # Non-compliant: Button is visible or setting doesn't exist
    exit 1
}