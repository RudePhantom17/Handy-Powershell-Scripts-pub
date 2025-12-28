<#
.SYNOPSIS
    Synchronizes Windows time settings with a specified time server.
.DESCRIPTION
    This script stops the Windows Time service, configures a specific time server,
    restarts the service, and forces time synchronization. Used as part of Intune 
    Proactive Remediation to fix time synchronization issues.
.OUTPUTS
    Exit Code 0: Time synchronization completed successfully
    Exit Code 1: Script encountered an error during synchronization
.NOTES
    Version:        1.0
    Author:         
    Creation Date:  2024
    Purpose/Change: Initial script development
#>
#
try {
    # Stop the Windows Time service
    Write-Host "Stopping Windows Time service..." -ForegroundColor Yellow
    Stop-Service w32time -Force

    # Configure the time server (default: time.windows.com)
    $TimeServer = "time.windows.com"
    Write-Host "Configuring time server to $TimeServer..." -ForegroundColor Green
    $configResult = w32tm /config /manualpeerlist:$TimeServer /syncfromflags:manual /reliable:YES /update
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to configure time server. Result: $configResult"
    }

    # Start the Windows Time service
    Write-Host "Starting Windows Time service..." -ForegroundColor Yellow
    Start-Service w32time -ErrorAction Stop

    # Force synchronization
    Write-Host "Forcing time synchronization..." -ForegroundColor Green
    $syncResult = w32tm /resync
    if ($LASTEXITCODE -ne 0) {
        throw "Time synchronization failed. Result: $syncResult"
    }

    # Verify sync status
    Start-Sleep -Seconds 5
    $source = w32tm /query /source
    if ($source -notlike "*$TimeServer*") {
        throw "Time source verification failed. Current source: $source"
    }

    Write-Host "Time synchronization completed successfully!" -ForegroundColor Cyan
    exit 0
}
catch {
    Write-Error "Error occurred: $_"
    exit 1
}
