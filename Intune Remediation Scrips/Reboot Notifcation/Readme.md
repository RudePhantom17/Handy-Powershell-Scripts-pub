# Reboot Notification

This folder contains PowerShell scripts for detecting device uptime and notifying users when a reboot is recommended or required. These scripts are designed for use with Microsoft Intune Remediation or as standalone utilities to help maintain device health and compliance by encouraging regular reboots.

## Contents

-**Detect_DeviceUptime7.ps1**

  Detection script that checks the device's uptime using `Get-ComputerInfo`. If the device has not rebooted in 7 days or more, it returns exit code 1 and outputs a message to notify the user to reboot; otherwise, it returns exit code 0.

-**Remediate_DeviceUptime7.ps1**

  Remediation script that displays a toast notification to the user if the device has not rebooted in 7 days. The notification encourages the user to restart their device for performance and stability reasons. The script uses custom branding and ensures the notification is registered with the Windows Action Center.

-**Last_Reboot_Detection.ps1**

  Advanced detection script that determines the last reboot or shutdown time, accounting for Fast Boot settings and event logs. If the device has not rebooted within the specified delay (default: 7 days), it returns exit code 1 and outputs the last reboot time.

-**Last_Reboot_Remediation.ps1**

  Remediation script that displays a branded toast notification to the user, warning them if their device has not rebooted in the specified number of days. Optionally, it can provide a "Restart now" button that triggers a system reboot after a short delay.

-**Readme.md**

  This documentation file.

## Usage

1.**Detection scripts** (`Detect_DeviceUptime7.ps1`, `Last_Reboot_Detection.ps1`)

   Use as detection scripts in Intune Remediation to check if a device has exceeded the recommended uptime threshold.

2.**Remediation scripts** (`Remediate_DeviceUptime7.ps1`, `Last_Reboot_Remediation.ps1`)

   Use as remediation scripts in Intune Remediation to display notifications and prompt users to reboot if needed.

## Notes

- Scripts are intended for use on Windows 10/11 devices managed by Intune.
- Toast notifications use custom branding and can be configured for your organization.
- Scripts account for Fast Boot and event log scenarios to accurately determine uptime.
- Always test scripts in a non-production environment before wide deployment.

---
