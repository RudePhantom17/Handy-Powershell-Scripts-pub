# Intune Management Extension Notifications

This folder contains PowerShell scripts for detecting and remediating notification settings for the Intune Management Extension on Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to ensure that notifications for the Intune Management Extension are properly enabled for end users.

## Contents

-**Detection.ps1**

  Detection script that checks the current user's registry settings to verify if notifications for the Intune Management Extension are enabled (`Enabled` property) and if urgent notifications are allowed (`AllowUrgentNotifications` property). If notifications are not enabled or urgent notifications are not allowed, the script exits with code 1 to trigger remediation.

-**Remediation.ps1**

  Remediation script that updates the current user's registry settings to ensure notifications are enabled for the Intune Management Extension. It removes the `Enabled` property (if present) and sets `AllowUrgentNotifications` to `1`.

## Usage

1.**Detection.ps1**

   Use as a detection script in Intune Remediation to check if Intune Management Extension notifications are enabled for the logged-on user.

2.**Remediation.ps1**

   Use as a remediation script in Intune Remediation to enable notifications and allow urgent notifications for the Intune Management Extension.

## Notes

- These scripts modify registry settings under the current user's hive (`HKU`) and require appropriate permissions.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are intended for use in environments managed by Microsoft Intune.

---
