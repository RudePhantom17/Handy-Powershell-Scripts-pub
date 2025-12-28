# Remove Unwanted Apps

This folder contains PowerShell scripts for detecting and removing unwanted built-in Windows applications ("bloatware") from devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help maintain a clean and secure Windows environment.

## Contents

-**removewindowsapps.ps1**

  Main script for removing built-in Windows apps during device provisioning or remediation.

- Logs all actions to `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\win32-WindowsCleanup.log`.
- Removes a predefined list of built-in Windows Store apps (such as Xbox, Skype, Feedback Hub, Wallet, and more).
- Includes logging functions and version history.
- Designed for use with Intune Management Extension.

-**install.ps1**

  Script to assist with installation or deployment of the removal utility.

-**uninstall.ps1**

  Script to assist with uninstallation or cleanup related to the removal utility.

## Usage

1.**removewindowsapps.ps1**

   Run this script as an administrator or deploy via Intune Remediation to remove unwanted built-in Windows apps.

   The script will log all actions and results to the specified log file.

2.**install.ps1 / uninstall.ps1**

   Use these scripts as needed for setup or cleanup.

## Notes

- The removal script is customizable; you can edit the `$builtinappstoremove` array to add or remove app package names as needed.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are intended for use on Windows 10/11 devices managed by Intune.

---
