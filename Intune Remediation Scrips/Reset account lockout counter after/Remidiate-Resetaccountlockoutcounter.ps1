<# 
.INFORMATION 
   Description:    Script to remediate Reset Account Lockout Counter policy
   Author:         Kane Walsh
   Version:        1.0
   Date:           16/06/2025 
   Requires:       Administrative privileges to modify registry
.VERSION
  16/06/2025    1.0        First Version
#> 

# Define the registry path for Reset Account Lockout Counter
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout"

# Define the registry value name we're setting
$valueName = "ResetLockoutCount"

# Define the value we want to set (15 minutes is standard)
$expectedValue = 15

try {
    # Check if the registry path exists, create it if it doesn't
    if (!(Test-Path $registryPath)) {
        # Create new registry key with Force parameter to create parent keys if needed
        New-Item -Path $registryPath -Force | Out-Null
        Write-Host "Created new registry path: $registryPath"
    }

    # Set the registry value to our expected value
    Set-ItemProperty -Path $registryPath -Name $valueName -Value $expectedValue -Type DWord -Force
    Write-Host "Successfully set Reset account lockout counter to $expectedValue minutes"

    # Verify the change was successful by reading the value back
    $currentValue = Get-ItemProperty -Path $registryPath -Name $valueName
    if ($currentValue.$valueName -eq $expectedValue) {
        # If verification passes, output success and exit with code 0
        Write-Host "Verification successful: Reset account lockout counter is now set to $expectedValue minutes"
        exit 0
    } else {
        # If verification fails, output error and exit with code 1
        Write-Host "Verification failed: Value not set correctly"
        Write-Host "Current value: $($currentValue.$valueName)"
        exit 1
    }
} catch {
    # Handle any errors that occur during execution
    Write-Error "Error setting reset account lockout counter: $_"
    exit 1
}