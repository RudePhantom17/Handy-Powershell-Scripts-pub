# HP Removal Remediation Scripts

This folder contains PowerShell scripts for detecting and removing HP bloatware and unwanted HP utilities from Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help maintain a clean and secure device environment, especially on HP hardware.

## Contents

-**Detect-HPBloatware.ps1**

  Detection script that checks for the presence of HP bloatware, built-in HP apps, and HP Wolf Security products. If any are found, the script exits with code 1 to trigger remediation; otherwise, it exits with code 0.

-**Remove-HPBloatware.ps1**

  Remediation script that attempts to remove detected HP bloatware and utilities. This includes:

- Removing built-in HP Appx packages and provisioned packages for all users.
- Uninstalling HP programs via standard uninstallers, MSI, or custom uninstall commands.
- Special handling for HP Support Assistant, HP Connection Optimizer, HP Documentation, and HP Wolf Security products.
- Logging actions and warnings for any uninstall failures.

## What These Scripts Remove

- HP built-in Appx packages (e.g., HP JumpStarts, HP Support Assistant, HP Sure Shield AI, HP System Information, myHP, etc.)
- HP utilities and programs (e.g., HP Client Security Manager, HP Connection Optimizer, HP Sure Click, HP Wolf Security, HP Support Assistant, and more)
- HP Wolf Security applications via MSI if present

## Usage

1.**Detect-HPBloatware.ps1**

   Use as a detection script in Intune Remediation to check for HP bloatware and utilities.

2.**Remove-HPBloatware.ps1**

   Use as a remediation script in Intune Remediation to remove detected HP bloatware and utilities.

## Notes

- Scripts require administrative privileges to uninstall system applications and modify provisioned packages.
- Always test scripts in a non-production environment before wide deployment.
- The removal process covers both Appx (modern) and traditional Win32/MSI applications.
- Some uninstall operations may require a reboot to complete fully.

---

*Scripts adapted from community sources and customized for various environments.*
