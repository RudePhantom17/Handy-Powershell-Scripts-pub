# Unpin Windows Store

This folder contains PowerShell scripts for detecting and unpinning the Microsoft Store app from the Windows taskbar. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help manage the appearance of the Windows taskbar in enterprise environments.

## Contents

- **detect.ps1**Detection script that checks if the Microsoft Store app is pinned to the taskbar. If it is pinned, the script exits with code 1 (indicating remediation is needed); if not pinned, it exits with code 0.
- **fix.ps1**
  Remediation script that finds the Microsoft Store app and executes the "Unpin from taskbar" action using COM automation. This script will unpin the Store app if it is currently pinned.

## Usage

1. **detect.ps1**Use as a detection script in Intune Remediation to check if the Microsoft Store is pinned to the taskbar.
2. **fix.ps1**
   Use as a remediation script in Intune Remediation to unpin the Microsoft Store from the taskbar if detected.

## Notes

- These scripts use COM automation and must be run in a user context (not SYSTEM) to interact with the taskbar.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are provided as community contributions and come with no warranty.

---
