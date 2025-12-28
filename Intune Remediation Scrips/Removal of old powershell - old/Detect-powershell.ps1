
<#
.SYNOPSIS
    Detection script for PowerShell 7.5.2 and 7.5.3 installation status as part of Intune Remediation.

.DESCRIPTION
    This script performs comprehensive checks for PowerShell 7.5.2 and 7.5.3 installations on the system. 
    It's designed to work as a detection script for Microsoft Intune Proactive Remediation.
    
    The script uses multiple detection methods:
    1. Registry check in both 64-bit and 32-bit paths
    2. WMI query of Add/Remove Programs
    
    PowerShell 7.5.2 or 7.5.3 is considered installed if found in either location. The script returns:
    - Exit code 0 (Compliant) if neither PowerShell 7.5.2 nor 7.5.3 is installed
    - Exit code 1 (Non-compliant) if PowerShell 7.5.2 or 7.5.3 is installed in any location

.NOTES
    Version:        1.1
    Author:         kane Walsh
    Creation Date:  2025-11-07
    Purpose/Change: Initial script development
    1.1 Added Registry checks as well as Add and remove programs
    
    Intune Remediation Type: Detection Script
    Required Permissions: Local Administrator
    OS Support: Windows 10/11

.EXAMPLE
    .\Detect-powershell.ps1
    Runs the detection script and returns compliance status

.OUTPUTS
    String: "PowerShell 7.5.3 is installed" or "PowerShell 7.5.3 is not installed"
    Exit Code: 0 (Compliant) or 1 (Non-compliant)

.LINK
    https://learn.microsoft.com/en-us/mem/intune/fundamentals/proactive-remediations
#>

#Requires -RunAsAdministrator
#Requires -Version 5.1

# Set strict mode to catch common scripting mistakes
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-PowerShellFromRegistry {
    # Define standard version-specific registry paths
    $standardPaths = @(
        @{
            Version = '7.5.3'
            Paths = @(
                'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.3-win-x64',
                'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.3-win-x64'
            )
        },
        @{
            Version = '7.5.2'
            Paths = @(
                'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.2-win-x64',
                'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.2-win-x64'
            )
        }
    )

    # Define GUID-based paths that require version verification
    $guidPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{E8159677-ACF8-4D64-9D36-5C36B8BBEA39}',
        'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{1285c164-e6ee-4760-9700-53b6d5151739}'
    )
    
    $foundVersions = @()
    
    # Check standard registry paths first
    foreach ($versionInfo in $standardPaths) {
        foreach ($path in $versionInfo.Paths) {
            try {
                if (Test-Path $path) {
                    $info = Get-ItemProperty -Path $path -ErrorAction Stop
                    Write-Host "PowerShell $($versionInfo.Version) found in registry at: $path"
                    $foundVersions += $versionInfo.Version
                    break # Found this version, move to next
                }
            } catch {
                Write-Host "Failed to query registry path: $path"
            }
        }
    }

    # Check GUID-based paths
    foreach ($path in $guidPaths) {
        try {
            if (Test-Path $path) {
                $info = Get-ItemProperty -Path $path -ErrorAction Stop
                # Check multiple registry values for version information
                $version = $null
                
                # Check DisplayVersion first
                if ($info.DisplayVersion) {
                    $version = $info.DisplayVersion
                # Fall back to Version if DisplayVersion is not present
                } elseif ($info.Version) {
                    $version = $info.Version
                # Check DisplayName for embedded version
                } elseif ($info.DisplayName -match '(7\.5\.[23])') {
                    $version = $matches[1]
                }

                # Normalize version format and validate
                if ($version) {
                    # Clean up version string and ensure proper format
                    $version = $version.Trim()
                    if ($version -match '(7\.5\.[23])') {
                        $cleanVersion = $matches[1]
                        Write-Host "PowerShell $cleanVersion found in registry at: $path (Source: $($info.DisplayName), Version: $version)"
                        $foundVersions += $cleanVersion
                    }
                }
            }
        } catch {
            Write-Host "Failed to query GUID path: $path - $_"
        }
    }
    
    if ($foundVersions.Count -gt 0) {
        $script:detectedVersions = $foundVersions
        return $true
    }
    return $false
}

function Get-PowerShellFromARP {
    try {
        $targetVersions = @('7.5.2', '7.5.3')
        $foundVersions = @()
        
        $pwshInstalls = Get-WmiObject -Class Win32_Product | Where-Object {
            $_.Name -like "PowerShell*"
        }
        
        foreach ($install in $pwshInstalls) {
            if ($install.Version -in $targetVersions) {
                Write-Host "PowerShell $($install.Version) found in Add/Remove Programs"
                $foundVersions += $install.Version
            }
        }
        
        if ($foundVersions.Count -gt 0) {
            $script:detectedVersions += $foundVersions
            return $true
        }
    } catch {
        Write-Host "Failed to query Add/Remove Programs: $_"
    }
    return $false
}

# Initialize script-scoped variable for version tracking
$script:detectedVersions = @()

try {
    $installedInRegistry = Get-PowerShellFromRegistry
    $installedInARP = Get-PowerShellFromARP
    
    # PowerShell is considered installed if found in either location
    if ($installedInRegistry -or $installedInARP) {
        $locations = @()
        if ($installedInRegistry) { $locations += "Registry" }
        if ($installedInARP) { $locations += "Add/Remove Programs" }
        
        # Get unique versions found and sort them
        $uniqueVersions = $script:detectedVersions | Select-Object -Unique | Sort-Object
        
        # Format the output nicely
        $versionsStr = $uniqueVersions -join ', '
        $locationsStr = $locations -join ' and '
        Write-Host "PowerShell version(s) $versionsStr found in: $locationsStr"
        
        exit 1  # Non-compliant - Remediation needed
    } else {
        Write-Host "Neither PowerShell 7.5.2 nor 7.5.3 is installed in Registry or Add/Remove Programs"
        exit 0  # Compliant - No remediation needed
    }
} catch {
    # Log any errors and exit with error code
    Write-Error "Error occurred while checking PowerShell installation: $_"
    exit 1  # Error during detection, trigger remediation
}
        $foundVersions = @()
        
        $pwshInstalls = Get-WmiObject -Class Win32_Product | Where-Object {
            $_.Name -like "PowerShell*"
        }
        
        foreach ($install in $pwshInstalls) {
            if ($install.Version -in $targetVersions) {
                Write-Host "PowerShell $($install.Version) found in Add/Remove Programs"
                $foundVersions += $install.Version
            }
        }
        
        if ($foundVersions.Count -gt 0) {
            $script:detectedVersions += $foundVersions
            return $true
        }
 catch {
        Write-Host "Failed to query Add/Remove Programs: $_"
    }
    return $false


# Initialize script-scoped variable for version tracking
$script:detectedVersions = @()

# Initialize script-scoped variable for version tracking
$script:detectedVersions = @()

try {
    $installedInRegistry = Get-PowerShellFromRegistry
    $installedInARP = Get-PowerShellFromARP
    
    # PowerShell is considered installed if found in either location
    if ($installedInRegistry -or $installedInARP) {
        $locations = @()
        if ($installedInRegistry) { $locations += "Registry" }
        if ($installedInARP) { $locations += "Add/Remove Programs" }
        
        # Get unique versions found and sort them
        $uniqueVersions = $script:detectedVersions | Select-Object -Unique | Sort-Object
        
        # Format the output nicely
        $versionsStr = $uniqueVersions -join ', '
        $locationsStr = $locations -join ' and '
        Write-Host "PowerShell version(s) $versionsStr found in: $locationsStr"
        
        exit 1  # Non-compliant - Remediation needed
    } else {
        Write-Host "Neither PowerShell 7.5.2 nor 7.5.3 is installed in Registry or Add/Remove Programs"
        exit 0  # Compliant - No remediation needed
    }
} catch {
    # Log any errors and exit with error code
    Write-Error "Error occurred while checking PowerShell installation: $_"
    exit 1  # Error during detection, trigger remediation
}
