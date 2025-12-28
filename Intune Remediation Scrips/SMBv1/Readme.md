# SMBv1

This folder contains PowerShell scripts for detecting and disabling the SMBv1 protocol on Windows devices. Disabling SMBv1 is a critical security best practice, as this legacy protocol is vulnerable to several well-known exploits. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help ensure SMBv1 is not enabled in your environment.

## Contents

- **detect-smbv1.ps1**Detection script that checks if SMBv1 is enabled on the device using `Get-SmbServerConfiguration`. If SMBv1 is disabled, the script exits with code 0; if enabled, it exits with code 1.
- **remediate-smbv1.ps1**
  Remediation script that disables SMBv1 by setting `EnableSMB1Protocol` to `0` using `Set-SmbServerConfiguration`.

## Usage

1. **detect-smbv1.ps1**Use as a detection script in Intune Remediation to check if SMBv1 is enabled.
2. **remediate-smbv1.ps1**
   Use as a remediation script in Intune Remediation to disable SMBv1 if detected.

## Notes

- These scripts require administrative privileges and should be run in a 64-bit PowerShell session.
- Disabling SMBv1 is strongly recommended for all modern Windows environments.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are provided as community contributions and come with no warranty.

---
