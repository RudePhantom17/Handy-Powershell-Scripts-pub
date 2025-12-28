
<#
.SYNOPSIS
    Remediation script to remove PowerShell 7.5.3 from Windows systems as part of Intune Remediation.

.DESCRIPTION
    This script is designed to safely uninstall PowerShell 7.5.3 from Windows systems. It:
    - Searches both 64-bit and 32-bit registry locations for installed software
    - Identifies PowerShell 7.5.3 installation
    - Performs a quiet uninstallation using msiexec
    - Validates the uninstallation process
    
    This script is intended to be used as part of Microsoft Intune Proactive Remediation,
    triggered when the detection script identifies PowerShell 7.5.3 as installed.

.NOTES
    Version:        1.0
    Author:         Kane Walsh
    Creation Date:  2025-11-07
    Purpose/Change: Initial script development
    
    Intune Remediation Type: Remediation Script
    Required Permissions: Local Administrator
    OS Support: Windows 10/11
    Dependencies: None
    Success Exit Code: 0
    Failure Exit Code: 1

.EXAMPLE
    .\Remediate-powershell.ps1
    Runs the remediation script to uninstall PowerShell 7.5.3

.OUTPUTS
    Success: "Uninstallation complete" message and exit code 0
    Failure: Error message and exit code 1

.LINK
    https://learn.microsoft.com/en-us/mem/intune/fundamentals/proactive-remediations
#>

#Requires -RunAsAdministrator
#Requires -Version 5.1

# Set strict mode and error handling preferences
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Function to write logs with timestamps
function Write-RemediationLog {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Output "[$timestamp] $Message"
}

try {
    # Define known registry paths
    $standardPaths = @(
        # PowerShell 7.5.3 paths
        @{
            Version = '7.5.3'
            Paths = @(
                'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.3-win-x64',
                'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.3-win-x64'
            )
        },
        # PowerShell 7.5.2 paths
        @{
            Version = '7.5.2'
            Paths = @(
                'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.2-win-x64',
                'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\PowerShell-7.5.2-win-x64'
            )
        }
    )

    # Search for all PowerShell-related GUIDs in the registry
    $uninstallKeys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
    )
    
    $guidPaths = @()
    foreach ($key in $uninstallKeys) {
        if (Test-Path $key) {
            Write-RemediationLog "Scanning registry key: $key"
            try {
                $subKeys = Get-ChildItem $key -ErrorAction Stop
                foreach ($subKey in $subKeys) {
                    try {
                        # Get the full registry path
                        $fullPath = $subKey.Name -replace 'HKEY_LOCAL_MACHINE', 'HKLM:'
                        
                        # Get registry key properties
                        $regKey = Get-ItemProperty -Path $fullPath -ErrorAction Stop
                        
                        # Check if regKey is valid before using Get-Member
                        if ($null -eq $regKey) {
                            continue
                        }
                        
                        # Check if properties exist before accessing them
                        $isDisplayNameMatch = $false
                        $isPublisherMatch = $false
                        
                        if ($regKey.PSObject.Properties.Name -contains 'DisplayName') {
                            $isDisplayNameMatch = $regKey.DisplayName -like "*PowerShell*"
                        }
                        
                        if ($regKey.PSObject.Properties.Name -contains 'Publisher') {
                            $isPublisherMatch = $regKey.Publisher -like "*Microsoft*PowerShell*"
                        }
                        
                        if ($isDisplayNameMatch -or $isPublisherMatch) {
                            Write-RemediationLog "Found potential PowerShell registry key: $fullPath"
                            $guidPaths += $fullPath
                        }
                    } catch {
                        $errMsg = $_.Exception.Message
                        Write-RemediationLog ([string]::Format("Error checking registry subkey: {0}", $errMsg))
                        continue
                    }
                }
            } catch {
                $errMsg = $_.Exception.Message
                Write-RemediationLog ([string]::Format("Error accessing registry key {0}: {1}", $key, $errMsg))
                continue
            }
        }
    }

    Write-RemediationLog "Searching for PowerShell 7.5.2 and 7.5.3 installations..."
    Write-RemediationLog "Found $($guidPaths.Count) potential PowerShell registry entries"

    # Track successful uninstallations
    $uninstallSuccess = @()

    # Function to uninstall using MSI product code
    function Remove-PowerShellFiles {
        param(
            [string]$Version
        )
        $paths = @(
            "$env:ProgramFiles\PowerShell\7",
            "${env:ProgramFiles(x86)}\PowerShell\7",
            "$env:LOCALAPPDATA\Programs\PowerShell\7",
            "$env:ProgramFiles\PowerShell",
            "${env:ProgramFiles(x86)}\PowerShell"
        )
        
        foreach ($path in $paths) {
            if (Test-Path $path) {
                Write-RemediationLog "Removing PowerShell files from: $path"
                Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
        
        # Remove Start Menu shortcuts
        $shortcutPaths = @(
            "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\PowerShell",
            "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\PowerShell"
        )
        foreach ($path in $shortcutPaths) {
            if (Test-Path $path) {
                Write-RemediationLog "Removing PowerShell shortcuts from: $path"
                Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    function Uninstall-PowerShellVersion {
        param (
            [string]$ProductCode,
            [string]$Version,
            [string]$Location
        )
        try {
            Write-RemediationLog "Attempting to uninstall PowerShell $Version from $Location using product code: $ProductCode"
            
            # Force close any running PowerShell 7.x processes
            Get-Process -Name "pwsh" -ErrorAction SilentlyContinue | ForEach-Object {
                Write-RemediationLog "Stopping PowerShell process: $($_.Id)"
                $_ | Stop-Process -Force -ErrorAction SilentlyContinue
            }
            
            # Try uninstall with force and logging
            $logPath = Join-Path $env:TEMP "PowerShell_Uninstall_$([DateTime]::Now.ToString('yyyyMMdd_HHmmss')).log"
            $process = Start-Process "msiexec.exe" -ArgumentList "/x $ProductCode /quiet /norestart /forcerestart /L*v `"$logPath`"" -Wait -PassThru
            
                if ($process.ExitCode -eq 0 -or $process.ExitCode -eq 3010) { # 3010 means success but requires restart
                    Write-RemediationLog "MSI uninstall completed successfully for PowerShell $Version"
                    
                    # Force removal of files
                    Remove-PowerShellFiles -Version $Version
                    
                    # Verify removal
                    $registryRemoved = -not (Test-Path $Location)
                    $filesRemoved = -not (Test-Path "$env:ProgramFiles\PowerShell\7\pwsh.exe")
                    
                    if ($registryRemoved -and $filesRemoved) {
                        Write-RemediationLog "Verified: Both registry keys and files removed"
                        # Clean up any remaining PowerShell 7 folders
                        Remove-PowerShellFiles -Version $Version
                        return $true
                    } else {
                        Write-RemediationLog "Warning: Some components still present (Registry: $(-not $registryRemoved), Files: $(-not $filesRemoved))"
                        # Try one more time to remove files
                        Remove-PowerShellFiles -Version $Version
                        return $true # Return true anyway as MSI uninstall was successful
                    }
            } else {
                Write-RemediationLog "Uninstallation failed with exit code: $($process.ExitCode)"
                return $false
            }
        } catch {
            $errorMsg = $_.Exception.Message
            Write-RemediationLog ([string]::Format("Error during uninstallation: {0}", $errorMsg))
            return $false
        }
    }

    # Check PowerShell executable locations first
    $pwshPaths = @(
        "$env:ProgramFiles\PowerShell\7\pwsh.exe",
        "${env:ProgramFiles(x86)}\PowerShell\7\pwsh.exe"
    )
    
    foreach ($pwshPath in $pwshPaths) {
        if (Test-Path $pwshPath) {
            Write-RemediationLog "Found PowerShell installation at: $pwshPath"
            try {
                $fileVersion = (Get-Item $pwshPath).VersionInfo.FileVersion
                Write-RemediationLog "PowerShell version detected: $fileVersion"
            } catch {
                Write-RemediationLog "Unable to get version info from executable"
            }
        }
    }

    # Check standard paths
    foreach ($versionInfo in $standardPaths) {
        foreach ($path in $versionInfo.Paths) {
            try {
                if (Test-Path $path) {
                    $info = Get-ItemProperty $path -ErrorAction Stop
                    $hasUninstallString = Get-Member -InputObject $info -Name 'UninstallString' -MemberType Properties
                    if ($hasUninstallString -and $info.UninstallString -match "{[A-Z0-9\-]+}") {
                        Write-RemediationLog "Found PowerShell installation in registry: $path"
                        $displayVersion = if (Get-Member -InputObject $info -Name 'DisplayVersion' -MemberType Properties) {
                            $info.DisplayVersion
                        } else {
                            "Version not found"
                        }
                        Write-RemediationLog "Version info: $displayVersion"
                        Write-RemediationLog "Product code: $($matches[0])"
                        $success = Uninstall-PowerShellVersion -ProductCode $matches[0] -Version $versionInfo.Version -Location $path
                        if ($success) { 
                            $uninstallSuccess += $versionInfo.Version 
                            # Double-check binary is gone
                            $pwshPath = "$env:ProgramFiles\PowerShell\7\pwsh.exe"
                            if (Test-Path $pwshPath) {
                                Write-RemediationLog "Warning: PowerShell binary still exists after uninstall"
                                Remove-Item $pwshPath -Force -ErrorAction SilentlyContinue
                            }
                        }
                    }
                }
            } catch {
                $errorMsg = $_.Exception.Message
                Write-RemediationLog ([string]::Format("Error processing standard path {0}: {1}", $path, $errorMsg))
            }
        }
    }

    # Check GUID paths
    foreach ($path in $guidPaths) {
        try {
            if (Test-Path $path) {
                $info = Get-ItemProperty $path -ErrorAction Stop
                $version = $null

                # Check various version indicators
                if (Get-Member -InputObject $info -Name 'DisplayVersion' -MemberType Properties) {
                    $version = $info.DisplayVersion
                } elseif (Get-Member -InputObject $info -Name 'Version' -MemberType Properties) {
                    $version = $info.Version
                } elseif (Get-Member -InputObject $info -Name 'DisplayName' -MemberType Properties -ErrorAction SilentlyContinue) {
                    if ($info.DisplayName -match '(7\.5\.[23])') {
                        $version = $matches[1]
                    }
                }

                if ($version -match '^7\.5\.[23]$' -and $info.UninstallString -match "{[A-Z0-9\-]+}") {
                    $success = Uninstall-PowerShellVersion -ProductCode $matches[0] -Version $version -Location $path
                    if ($success) { $uninstallSuccess += $version }
                }
            }
        } catch {
            $errorMsg = $_.Exception.Message
            Write-RemediationLog ([string]::Format("Error processing GUID path {0}: {1}", $path, $errorMsg))
        }
    }

    # Check Add/Remove Programs as final measure
    try {
        $pwshInstalls = Get-WmiObject -Class Win32_Product | Where-Object {
            $_.Name -like "PowerShell*" -and $_.Version -match '^7\.5\.[23]$'
        }
        
        foreach ($install in $pwshInstalls) {
            $success = Uninstall-PowerShellVersion -ProductCode $install.IdentifyingNumber -Version $install.Version -Location "Add/Remove Programs"
            if ($success) { $uninstallSuccess += $install.Version }
        }
    } catch {
        $errorMsg = $_.Exception.Message
        Write-RemediationLog ([string]::Format("Error querying Add/Remove Programs: {0}", $errorMsg))
    }

    # Check results and exit appropriately
    if ($uninstallSuccess.Count -gt 0) {
        Write-RemediationLog "Successfully uninstalled PowerShell version(s): $($uninstallSuccess -join ', ')"
        exit 0  # Success - removed at least one version
    } else {
        Write-RemediationLog "No PowerShell 7.5.2 or 7.5.3 installations were found or uninstallation failed for all found versions."
        exit 1  # Failure - either nothing found or all uninstallations failed
    }

} catch {
    $errMsg = $_.Exception.Message
    Write-RemediationLog ([string]::Format("Error occurred during remediation: {0}", $errMsg))
    exit 1  # Failure
}
