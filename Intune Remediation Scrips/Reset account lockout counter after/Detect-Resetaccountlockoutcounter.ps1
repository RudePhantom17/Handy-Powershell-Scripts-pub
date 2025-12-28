<# 
.INFORMATION 
   Description:    To detect Reset Account Lockout Counter setting
   Author:         Kane Walsh
   Version:        1.0
   Date:          16/06/2025 
   Requires:       Administrative privileges to read registry
.VERSION
  16/06/2025    1.0        First Version
#> 

# Define the registry path for Reset Account Lockout Counter
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout"

# Define the registry value name we're looking for
$valueName = "ResetLockoutCount"

# Define the expected value in minutes (15 minutes is standard)
$expectedValue = 15

try {
    # Attempt to get the registry value, returns null if not found
    $currentValue = Get-ItemProperty -Path $registryPath -Name $valueName -ErrorAction SilentlyContinue

    # Check if the registry key exists and matches expected value
    if ($currentValue -and $currentValue.$valueName -eq $expectedValue) {
        # Output compliance message if value matches expected
        Write-Host "Reset account lockout counter is compliant: Set to $expectedValue minutes"
        # Exit with success code
        exit 0
    } else {
        # Output non-compliance message if value doesn't match or doesn't exist
        Write-Host "Reset account lockout counter is non-compliant: Expected $expectedValue minutes"
        # If value exists but doesn't match, show current value
        if ($currentValue) {
            Write-Host "Current value: $($currentValue.$valueName) minutes"
        } else {
            # If value doesn't exist, indicate that
            Write-Host "Registry value not found"
        }
        # Exit with failure code to trigger remediation
        exit 1
    }
} catch {
    # Handle any errors during execution and log them
    Write-Error "Error checking reset account lockout counter: $_"
    # Exit with failure code if we encounter any errors
    exit 1
}