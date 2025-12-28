# Unquoted Service Paths Remediation Scripts

These scripts are designed to detect and remediate unquoted service paths in Windows, which is a potential security vulnerability. When a service path contains spaces and is not properly quoted, Windows can potentially execute the wrong program, creating a security risk.

## Scripts Overview

### 1. Detection Script (detect-UnquotedServicePaths.ps1)
This script scans the Windows registry for services with unquoted paths containing spaces. It:
- Checks all services in `HKLM:\SYSTEM\CurrentControlSet\Services`
- Identifies paths that contain spaces but aren't properly quoted
- Reports found vulnerabilities
- Returns appropriate exit codes for Intune integration

Exit Codes:
- 0: No issues found (compliant)
- 1: Unquoted paths found (non-compliant) or error occurred

### 2. Remediation Script (remediate-UnquotedServicePaths.ps1)
This script fixes any identified unquoted service paths by:
- Adding proper quotes around paths with spaces
- Preserving any command-line arguments
- Maintaining the correct registry value type (REG_SZ or REG_EXPAND_SZ)
- Logging all changes made

Exit Codes:
- 0: Remediation successful or no remediation needed
- 1: Error occurred during remediation

## Intune Implementation

### Setup Instructions
1. Navigate to Microsoft Intune admin center
2. Go to Reports > Endpoint Analytics > Proactive Remediations
3. Click "+ Create Script Package"
4. Fill in the following details:
   - Name: "Fix Unquoted Service Paths"
   - Description: "Detects and remediates unquoted service paths"
   - Publisher: Your organization
   - Detection script: Upload `detect-UnquotedServicePaths.ps1`
   - Remediation script: Upload `remediate-UnquotedServicePaths.ps1`

### Configuration Settings
- Run this script using the logged-on credentials: No
- Run script in 64-bit PowerShell: Yes
- Enforce script signature check: Optional (Enable if scripts are signed)

## Security Considerations
- Scripts require administrative privileges (handled by Intune)
- No user interaction required
- Changes are logged for auditing
- Original registry value types are preserved
- Error handling is implemented throughout

## Logging
Both scripts provide detailed logging:
- Detection script lists all found vulnerable services
- Remediation script logs all changes made, including:
  - Service names
  - Original paths
  - Updated paths
  - Any errors encountered

## Troubleshooting
Common issues and solutions:
1. Script execution fails
   - Verify Intune deployment settings
   - Check device is properly enrolled in Intune
   - Verify administrative permissions

2. No services detected
   - Verify registry access permissions
   - Check if running in correct context

3. Changes not applied
   - Check service permissions
   - Verify registry write permissions
   - Review logs for specific errors

## Technical Details
The scripts use:
- Regular expressions for path parsing
- Windows Registry manipulation
- Error handling and logging
- Exit codes for Intune integration
- Service path validation

## Support
For issues or questions:
1. Check the script logs
2. Review Intune deployment status
3. Contact your IT support team

---
*Note: Always test these scripts in a controlled environment before deploying