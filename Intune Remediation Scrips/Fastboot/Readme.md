# Fastboot

This folder contains PowerShell scripts for detecting and remediating the Fast Startup (Fastboot) feature in Windows via the registry. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help enforce power management best practices by disabling Fast Startup on managed devices.

## Contents

-**detect-fastboot.ps1**

  Detection script that checks if the `HiberbootEnabled` registry value is set to `0` under `HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power`. If compliant, it outputs "Compliant" and exits with code 0; otherwise, it outputs "Not Compliant" and exits with code 1.

-**remediate-fastboot.ps1**

  Remediation script that sets the `HiberbootEnabled` registry value to `0`, effectively disabling Fast Startup.

## Usage

1.**detect-fastboot.ps1**

   Use as a detection script in Intune Remediation to check if Fast Startup is disabled.

2.**remediate-fastboot.ps1**

   Use as a remediation script in Intune Remediation to enforce the required registry setting if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Disabling Fast Startup can help ensure consistent device startup behavior and may be required for certain enterprise scenarios.

---
