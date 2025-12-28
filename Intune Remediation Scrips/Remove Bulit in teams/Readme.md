# Remove Built-in Teams

This folder contains PowerShell scripts for detecting and removing the built-in Microsoft Teams Personal app from Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help manage or eliminate the pre-installed Teams app in enterprise environments.

## Contents

-**Teams-Detection.ps1**

  Detection script that checks if the Microsoft Teams Personal app is present for any user on the device. If not present, it outputs a message and exits with code 0; if present, it outputs a message and exits with code 1.

-**Teams-Removal.ps1**

  Remediation script that:

- Stops the Teams Personal app process if running.
- Removes the Microsoft Teams Personal app for all users.
- Outputs success or error messages for each step.

## Usage

1.**Teams-Detection.ps1**

   Use as a detection script in Intune Remediation to check if the built-in Teams app is present.

2.**Teams-Removal.ps1**

   Use as a remediation script in Intune Remediation to remove the built-in Teams app if detected.

## Notes

- These scripts use `Get-AppxPackage` and `Remove-AppPackage` with the `-AllUsers` flag to ensure removal for all users.
- Scripts require administrative privileges to remove apps for all users and to stop running processes.
- Always test scripts in a non-production environment before wide deployment.

---
