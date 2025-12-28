# PowerShell 7.5.3 Removal

This folder contains PowerShell scripts for detecting and removing PowerShell 7.5.3 installations from Windows systems. These scripts are designed for use with Microsoft Intune Remediation to maintain system consistency and remove potentially problematic PowerShell versions.

## Contents

-**Detect-powershell.ps1**

  Detection script that checks for PowerShell 7.5.3 installation using WMI queries. Returns exit code 1 if PowerShell 7.5.3 is found (requiring remediation) or exit code 0 if not installed or already removed.

-**Remediate-poweshell.ps1**

  Remediation script that safely removes PowerShell 7.5.3 when detected. Uses registry scanning for both 32-bit and 64-bit installations, performs clean MSI-based uninstallation, and includes comprehensive logging and validation.

## Usage

1.**Detection Script** (`Detect-powershell.ps1`)
   - Runs WMI queries to check for PowerShell 7.5.3 installation
   - Returns exit code 1 if found (non-compliant)
   - Returns exit code 0 if not found (compliant)
   - Includes comprehensive error logging

2.**Remediation Script** (`Remediate-poweshell.ps1`)
   - Automatically triggered when detection script finds PowerShell 7.5.3
   - Scans registry for installation details
   - Performs clean MSI uninstallation
   - Includes timestamp logging and validation
   - Returns exit code 0 on successful removal
   - Returns exit code 1 on failure

## Notes

- Scripts are designed for Windows 10/11 devices managed by Intune
- Requires administrative privileges for execution
- Uses WMI and registry operations for detection and removal
- Includes comprehensive error handling and logging
- Both scripts validate operations before proceeding
- Recommended to test in a controlled environment first
- Scripts can be deployed via Intune Proactive Remediation

---