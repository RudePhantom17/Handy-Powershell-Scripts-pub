
# Reset Account Lockout Counter Scripts

These PowerShell scripts are designed to detect and remediate the Reset Account Lockout Counter policy on Windows devices via Microsoft Intune. They manage the policy by modifying registry settings that control how frequently the failed login attempt counter resets.

## Scripts Overview

### 1. [Detect-Resetaccountlockoutcounter.ps1](vscode-file://vscode-app/c:/Program%20Files/Microsoft%20VS%20Code/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html)

Detection script that checks if the Reset Account Lockout Counter policy is set to the expected value (15 minutes).

**Key Features:**

* Checks registry path: `HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout`
* Verifies `ResetLockoutCount` value
* Returns:
  * Exit code 0: If value is compliant (set to 15 minutes)
  * Exit code 1: If value is non-compliant or missing

### 2. [Remidiate-Resetaccountlockoutcounter.ps1](vscode-file://vscode-app/c:/Program%20Files/Microsoft%20VS%20Code/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html)

Remediation script that sets the Reset Account Lockout Counter policy to the required value.

**Key Features:**

* Creates registry path if missing
* Sets `ResetLockoutCount` to 15 minutes
* Verifies the change was successful
* Requires administrative privileges

## Usage

### Intune Deployment

1. Upload [Detect-Resetaccountlockoutcounter.ps1](vscode-file://vscode-app/c:/Program%20Files/Microsoft%20VS%20Code/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html) as the detection script
2. Upload [Remidiate-Resetaccountlockoutcounter.ps1](vscode-file://vscode-app/c:/Program%20Files/Microsoft%20VS%20Code/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html) as the remediation script
3. Configure the following settings:
   * Run this script using the logged-on credentials: No
   * Enforce script signature check: No
   * Run script in 64-bit PowerShell: Yes

### Manual Testing

```powershell
# Run detection
.\Detect-Resetaccountlockoutcounter.ps1

# Run remediation (requires admin privileges)
.\Remidiate-Resetaccountlockoutcounter.ps1
```

## Requirements

* Windows 10/11
* PowerShell 5.1 or higher
* Administrative privileges
* Intune Management Extension (for Intune deployment)

## Registry Details

* **Path** : `HKLM:\SYSTEM\CurrentControlSet\Services\RemoteAccess\Parameters\AccountLockout`
* **Value Name** : `ResetLockoutCount`
* **Type** : DWORD
* **Expected Value** : 15 (minutes)

## Version History

* v1.0 (16/06/2025) - Initial release
  * Basic detection and remediation functionality
  * Support for 15-minute reset counter duration
  * Comprehensive error handling and logging

## Notes

* Scripts include error handling and logging
* Both scripts verify registry values before and after changes
* Compliant with Intune reporting requirements
* Always test in a controlled environment before deployment

## Author

Kane Walsh

## Security Considerations

* Requires administrative privileges to modify registry
* Changes security policies that affect user access
* Should be deployed with appropriate testing and change control
