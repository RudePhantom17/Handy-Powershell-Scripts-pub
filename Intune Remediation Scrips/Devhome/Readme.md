# Devhome

This folder contains PowerShell scripts for detecting and removing the Dev Home app on Windows 11 23H2 devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help manage the presence of the Dev Home app in enterprise environments.

## Contents

-**Detect-DevHome.ps1**

  Detection script that checks if the Dev Home app is installed on the device. Returns exit code 1 if found, 0 if not found.

-**Remove-DevHome.ps1**

  Remediation script that removes the Dev Home app from the device. Logs success or error to the console.

## Usage

1.**Detect-DevHome.ps1**

   Use as a detection script in Intune Remediation to determine if Dev Home is present.

2.**Remove-DevHome.ps1**

   Use as a remediation script in Intune Remediation to remove Dev Home if detected.

## Notes

- These scripts are intended for Windows 11 23H2 and later.
- Run scripts using the logged-on credentials and in 64-bit PowerShell.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are provided as community contributions and come with no warranty.

---
