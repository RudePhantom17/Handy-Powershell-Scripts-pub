#*********************************************************************
#========================
# Uninstall-TeamViewer-Simple.ps1
#========================
# This script will uninstall Teamviewer without audit functionality.
# Based on: https://github.com/dweger-scripts/Uninstall-Teamviewer
#========================
# Created: 06.28.2024
#========================
#*********************************************************************

#-------------------------------------------------
# Variables
#-------------------------------------------------
$logFolder = "C:\temp"
$RunTimestamp = get-date -Format "MM.dd.yyy-HH_mm_ss"
$logFileName = "TeamViewerUninstallLog-" + $RunTimestamp + ".txt"
$logFilePath = Join-Path $logFolder $logFileName

# Function to log output
function Log-Output {
    param (
        [string]$message
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "$timestamp - $message"
    Write-Host $logMessage
    Add-Content -Path $logFilePath -Value $logMessage
}

# Function to initialize logging
function Initialize-Logging {
    if (-not (Test-Path $logFolder)) {
        New-Item -ItemType Directory -Path $logFolder -Force | Out-Null
    }
    if (-not (Test-Path $logFilePath)) {
        New-Item -ItemType File -Path $logFilePath -Force | Out-Null
    }
}

# Initialize logging before any operations
Initialize-Logging

# Function to uninstall TeamViewer
function Uninstall-TeamViewer {
    try {
        Log-Output "Starting TeamViewer uninstallation..."
        
        # Stop TeamViewer processes and services
        Get-Process -Name teamviewer* -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        Get-Service 'teamviewer' -ErrorAction SilentlyContinue | Stop-Service -ErrorAction SilentlyContinue
        
        # Run uninstallers if present
        if (Test-Path ${env:ProgramFiles(x86)}"\TeamViewer\uninstall.exe") {
            & ${env:ProgramFiles(x86)}"\TeamViewer\uninstall.exe" /S | Out-Null
        }
        if (Test-Path ${env:ProgramFiles}"\TeamViewer\uninstall.exe") {
            & ${env:ProgramFiles}"\TeamViewer\uninstall.exe" /S | Out-Null
        }
        
        # Clean up registry entries
        $registryPaths = @(
            'HKLM:\SOFTWARE\WOW6432Node\TeamViewer',
            'HKLM:\SOFTWARE\WOW6432Node\TVInstallTemp',
            'HKLM:\SOFTWARE\TeamViewer',
            'HKLM:\SOFTWARE\TVInstallTemp'
        )
        
        foreach ($path in $registryPaths) {
            if (Test-Path $path) {
                Remove-Item -Path $path -Recurse -Force
                Log-Output "Removed registry key: $path"
            }
        }
        
        Log-Output "TeamViewer removal completed successfully."
    }
    catch {
        Log-Output "ERROR: TeamViewer removal failed."
        Log-Output $_.Exception.Message
    }
}

# Execute uninstallation
Uninstall-TeamViewer
