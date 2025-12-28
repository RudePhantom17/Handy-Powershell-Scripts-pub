# Teams

This folder contains PowerShell scripts for detecting and removing the Microsoft Teams Personal (Private) app from Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help manage or eliminate the pre-installed Teams Personal app in enterprise environments.

## Contents

- **Uninstall-PrivateTeamsDetection.ps1**Detection script that checks if the Microsoft Teams Personal app is installed for any user on the device. If not present, it outputs a message and exits with code 0; if present, it outputs a message and exits with code 1.
- **Uninstall-PrivateTeamsRemedaiton.ps1**
  Remediation script that attempts to remove the Microsoft Teams Personal app for all users. Outputs success or error messages for each step.

## Usage

1. **Uninstall-PrivateTeamsDetection.ps1**Use as a detection script in Intune Remediation to check if the Teams Personal app is present.
2. **Uninstall-PrivateTeamsRemedaiton.ps1**
   Use as a remediation script in Intune Remediation to remove the Teams Personal app if detected.

## Notes

- These scripts use `Get-AppxPackage` and `Remove-AppxPackage` with the `-AllUsers` flag to ensure removal for all users.
- Scripts require administrative privileges to remove apps for all users.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are provided as community contributions and come with no warranty.

---
