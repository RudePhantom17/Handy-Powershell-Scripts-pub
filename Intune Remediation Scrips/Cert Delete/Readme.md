# Cert Delete

This folder contains a PowerShell script for detecting and removing certificates issued by a specified Certificate Authority (CA) from the local machine certificate store. It is designed for use with Microsoft Intune Remediation or as a standalone utility to help maintain certificate hygiene on managed Windows devices.

## Contents

-**cert-delete.ps1**

  PowerShell script that:

- Finds and deletes all certificates in the LocalMachine\My store issued by the specified CA.
- Logs all actions, including which certificates were deleted or if none were found.
- Triggers an Intune sync after remediation and logs the result.
- Writes a log file to `C:\ProgramData\cert-delete-log.txt` for auditing and troubleshooting.

## Usage

1.**Edit parameters** as needed (e.g., change the `$CAName` value).

2.**Test** the script on a non-production device.

3.**Deploy** via Intune Remediation or run manually as an administrator.

## Notes

- The script must be run with administrative privileges to access the LocalMachine certificate store.
- All actions and errors are logged for review.
- Always test before deploying in a production environment.

---
