# Spotify

This folder contains PowerShell scripts for detecting and removing the Spotify application from Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help ensure that Spotify is not present on managed endpoints.

## Contents

- **Detection-Spotify.ps1**Detection script that checks for the presence of Spotify by searching default and custom installation paths (including user profiles and common program directories). If Spotify is found, the script exits with code 1 (indicating remediation is needed); if not found, it exits with code 0.
- **Remediate-Spotify.ps1**Remediation script that:

  - Stops any running Spotify processes.
  - Searches all user profiles and common installation directories for Spotify.
  - Uninstalls Spotify silently if found, removes related folders and shortcuts, and cleans up registry entries.
  - Removes leftover entries from Programs and Features for all users.
  - Logs actions to `C:\Scripts\*-Spotify-transcript.log` and cleans up logs older than 30 days.

## Usage

1. **Detection-Spotify.ps1**Use as a detection script in Intune Remediation to check if Spotify is present on the device.
2. **Remediate-Spotify.ps1**
   Use as a remediation script in Intune Remediation to remove Spotify if detected.

## Notes

- Scripts are intended to run in 64-bit PowerShell and may require administrative privileges.
- The remediation script is designed to be run as SYSTEM for full device coverage.
- Always test scripts in a non-production environment before wide deployment.
- The scripts are community-contributed and provided as-is; review and adapt as needed for your environment.

---
