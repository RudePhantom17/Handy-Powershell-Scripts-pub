<# 
.INFORMATION 
   Description:	Script to remediate Account Lockout Duration policy
   Author:	Kane Walsh
   Version:	1.0
   Date:	16/06/2025 
   Requires:	needs to run as system or admin to run
.VERSION
  16/06/2025	1.0		First Version
  
#> 

# Script to remediate Account Lockout Duration policy
# Requires elevation to modify registry

# Define the registry path for Account Lockout Duration
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout"

# Define the registry value name we're setting
$valueName = "LockoutDuration"

# Define the value we want to set (30 minutes is common best practice)
$expectedValue = 15

try {
    # Check if the registry path exists, create it if it doesn't
    if (!(Test-Path $registryPath)) {
        New-Item -Path $registryPath -Force | Out-Null
        Write-Host "Created new registry path: $registryPath"
    }

    # Set the registry value
    Set-ItemProperty -Path $registryPath -Name $valueName -Value $expectedValue -Type DWord -Force
    Write-Host "Successfully set Account lockout duration to $expectedValue minutes"

    # Verify the change
    $currentValue = Get-ItemProperty -Path $registryPath -Name $valueName
    if ($currentValue.$valueName -eq $expectedValue) {
        Write-Host "Verification successful: Account lockout duration is now set to $expectedValue minutes"
        exit 0
    } else {
        Write-Host "Verification failed: Value not set correctly"
        Write-Host "Current value: $($currentValue.$valueName)"
        exit 1
    }
} catch {
    # Handle any errors that occur during execution
    Write-Error "Error setting account lockout duration: $_"
    exit 1
}