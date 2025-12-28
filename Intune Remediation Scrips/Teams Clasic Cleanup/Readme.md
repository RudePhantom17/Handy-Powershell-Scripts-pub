# Teams Classic Cleanup

This folder contains PowerShell scripts for detecting and removing the legacy (Classic) Microsoft Teams application from Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help ensure that the old Teams Classic client is fully removed from all user profiles and the system.

## Contents

- **DetectTeamsClassic.ps1**Detection script that checks for the presence of the Teams Classic client on the device. If found, the script exits with code 1 (indicating remediation is needed); if not found, it exits with code 0.
- **Remidation-teamsclassic.ps1**Remediation script that:

  - Removes the Teams Machine-Wide Installer using WMI.
  - Iterates through all user profiles to locate and uninstall Teams Classic using `Update.exe`.
  - Deletes leftover Teams folders and Start Menu shortcuts for all users.
  - Logs all actions to a file in `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\`.

## Usage

1. **DetectTeamsClassic.ps1**Use as a detection script in Intune Remediation to check if Teams Classic is present.
2. **Remidation-teamsclassic.ps1**
   Use as a remediation script in Intune Remediation to remove Teams Classic if detected.

## Notes

- Scripts require administrative privileges to remove Teams for all users and system-wide installers.
- The remediation script uses transcript logging for auditing and troubleshooting.
- Always test scripts in a non-production environment before wide deployment.

---
