# Outlook New

This folder contains PowerShell scripts for detecting and removing the new Microsoft Outlook app ("Outlook for Windows") on Windows 11 23H2 devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help manage the deployment of the new Outlook app in enterprise environments.

## Contents

-**Detect-OutlookNew.ps1**

  Detection script that checks if the new Microsoft Outlook app is installed by searching for Appx packages with names matching `*OutlookForWindows*`. If found, the script exits with code 1 (indicating remediation is needed); if not found, it exits with code 0.

-**Remove-OutlookNew.ps1**

  Remediation script that attempts to remove the new Microsoft Outlook app by uninstalling any Appx packages matching `*OutlookForWindows*`. The script logs success or any errors encountered during removal.

## Usage

1.**Detect-OutlookNew.ps1**

   Use as a detection script in Intune Remediation to check if the new Outlook app is present.

2.**Remove-OutlookNew.ps1**

   Use as a remediation script in Intune Remediation to remove the new Outlook app if detected.

## Notes

- These scripts are intended for Windows 11 23H2 and later.
- Run scripts using the logged-on credentials and in 64-bit PowerShell.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are provided as community contributions and come with no warranty.

---
