<#
.SYNOPSIS
    Detects if Remote Server Administration Tools (RSAT) features are installed.
.DESCRIPTION
    This script checks for any RSAT features that are in a 'NotPresent' state,
    indicating they need to be installed. Used as part of Intune Proactive Remediation.
.OUTPUTS
    Exit Code 0: All RSAT features are installed
    Exit Code 1: One or more RSAT features are missing or script encountered an error
.NOTES
    Version:        1.0
    Author:         
    Creation Date:  2024
    Purpose/Change: Initial script development
#>

$ErrorActionPreference = "Stop"

try {
    # Query all RSAT features and filter for ones that aren't installed
    $rsatState = Get-WindowsCapability -Name RSAT* -Online | Where-Object { $_.State -eq "NotPresent" }
    
    if ($rsatState) {
        Write-Output "RSAT tools not fully installed"
        Exit 1
    } else {
        Write-Output "RSAT tools are installed"
        Exit 0
    }
} catch {
    Write-Error "Error checking RSAT tools: $($_.Exception.Message)"
    Exit 1
}
