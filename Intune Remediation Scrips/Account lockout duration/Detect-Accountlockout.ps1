<# 
.INFORMATION 
   Description:	To help manage Account Lockout
   Author:	Kane Walsh
   Version:	1.0
   Date:	16/06/2025 
   Requires:	na 
.VERSION
  16/06/2025	1.0		First Version
  
#> 

# Define the registry path for Account Lockout Duration
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout"

# Define the registry value name we're looking for
$valueName = "LockoutDuration"

# Define the expected value in minutes (30 minutes is common best practice)
$expectedValue = 15

try {
    # Attempt to get the registry value, returns null if not found
    $currentValue = Get-ItemProperty -Path $registryPath -Name $valueName -ErrorAction SilentlyContinue

    # Check if the registry key exists and matches expected value
    if ($currentValue -and $currentValue.$valueName -eq $expectedValue) {
        # Output compliance message and exit with success (0)
        Write-Host "Account lockout duration is compliant: Set to $expectedValue minutes"
        exit 0
    } else {
        # Output non-compliance message and exit with failure (1)
        Write-Host "Account lockout duration is non-compliant: Expected $expectedValue minutes"
        if ($currentValue) {
            Write-Host "Current value: $($currentValue.$valueName) minutes"
        } else {
            Write-Host "Registry value not found"
        }
        exit 1
    }
} catch {
    # Handle any errors that occur during execution
    Write-Error "Error checking account lockout duration: $_"
    exit 1
}