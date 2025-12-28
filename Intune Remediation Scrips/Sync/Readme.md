# Sync

This folder contains PowerShell scripts for detecting and remediating the status of the Intune sync scheduled task (`PushLaunch`) on Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to ensure devices are syncing with Intune regularly.

## Contents

- **AutoSyncDetect.ps1**Detection script that checks the last run time of the `PushLaunch` scheduled task. If the last sync was more than 2 days ago, the script exits with code 1 (non-compliant); if less than 2 days, it exits with code 0 (compliant).
- **AutoSyncRemediate.ps1**Remediation script that attempts to start the `PushLaunch` scheduled task to trigger an immediate Intune sync. The script exits with code 0 on success or 1 on failure.
- **Readme.md**
  This documentation file.

## Usage

1. **AutoSyncDetect.ps1**Use as a detection script in Intune Remediation to check if the device has synced with Intune in the last 2 days.
2. **AutoSyncRemediate.ps1**
   Use as a remediation script in Intune Remediation to trigger an Intune sync if the detection script finds non-compliance.

## Notes

- These scripts require administrative privileges to query and start scheduled tasks.
- Always test scripts in a non-production environment before wide deployment.
- Regular Intune sync is important to ensure device compliance and policy enforcement.

---
