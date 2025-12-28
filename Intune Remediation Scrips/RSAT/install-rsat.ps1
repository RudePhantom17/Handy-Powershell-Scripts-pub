<#
.SYNOPSIS
    Installs Remote Server Administration Tools (RSAT) features on Windows.
.DESCRIPTION
    This script installs any missing RSAT features using Windows Capability APIs.
    It's designed to run as an Intune Remediation script with full logging capabilities.
.OUTPUTS
    Exit Code 0: Installation successful or features already installed
    Exit Code 1: Installation failed
.NOTES
    Version:        1.0
    Author:         
    Creation Date:  2024
    Purpose/Change: Initial script development
#>

# Ensure script stops on first error
$ErrorActionPreference = "Stop"

# Define log file path in standard Intune location
$logFile = "$env:ProgramData\Microsoft\IntuneManagementExtension\Logs\RSAT-Install.log"

# Function to handle consistent logging
function Write-Log {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message
    )
    # Create timestamp and format log message
    $logMessage = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'): $Message"
    # Write to log file and console
    Add-Content -Path $logFile -Value $logMessage
    Write-Output $Message
}

try {
    Write-Log "Starting RSAT tools installation"
    
    # Query Windows for RSAT features that aren't currently installed
    $rsatFeatures = Get-WindowsCapability -Name RSAT* -Online | Where-Object { $_.State -eq "NotPresent" }
    
    if ($rsatFeatures) {
        # Install each missing RSAT feature
        foreach ($feature in $rsatFeatures) {
            Write-Log "Installing feature: $($feature.Name)"
            $feature | Add-WindowsCapability -Online
        }
        Write-Log "RSAT installation completed successfully"
        Exit 0
    } else {
        Write-Log "All RSAT features are already installed"
        Exit 0
    }
} catch {
    # Log any errors and exit with failure code
    $errorMessage = "Error installing RSAT tools: $($_.Exception.Message)"
    Write-Log $errorMessage
    Write-Error $errorMessage
    Exit 1
}