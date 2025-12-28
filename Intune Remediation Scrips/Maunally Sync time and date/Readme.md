# Manually Sync Time and Date

This folder contains a PowerShell script designed as an Intune Remediation script for synchronizing the system time and date on Windows devices. The script ensures accurate time settings, which are critical for authentication, logging, and network operations.

## Contents

-**sync-time-and-date.ps1**

  PowerShell script that:

- Stops the Windows Time service
- Configures the time server (default: `time.windows.com`)
- Starts the Windows Time service
- Forces a time synchronization
- Verifies the sync status and time source
- Provides detailed error handling and logging
- Returns appropriate exit codes for Intune reporting

## Usage

### As Intune Remediation Script

The script is designed to run as an Intune Remediation script with the following outcomes:
- Exit Code 0: Time synchronization completed successfully
- Exit Code 1: Script encountered an error during synchronization

### Manual Execution

Can also be run manually with administrative privileges to sync system time and date.

## Notes

- The script runs with system context when deployed via Intune
- Includes error handling and verification of sync status
- Logs all operations for visibility in Intune monitoring
- Accurate system time is essential for:
  - Domain authentication
  - Kerberos tickets
  - Security protocols
  - Certificate validation

## Requirements

- Windows operating system
- Administrative privileges (when run manually)
- Network connectivity to time.windows.com

---
