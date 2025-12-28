# DisableDomainCreds

This folder contains PowerShell scripts for detecting and remediating the "DisableDomainCreds" setting in Windows via the registry. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help enforce security best practices by disabling the storage of domain credentials on Windows devices.

## Contents

-**DisableDomainCreds-detection.ps1**

  Detection script that checks if the `DisableDomainCreds` registry value is set to `1` under `HKLM:\SYSTEM\CurrentControlSet\Control\Lsa`. If compliant, it outputs "Compliant" and exits with code 0; otherwise, it outputs "Not Compliant" and exits with code 1.

-**DisableDomainCreds-Remediation.ps1**

  Remediation script that sets the `DisableDomainCreds` registry value to `1` if it is not already set. After attempting remediation, it verifies the setting and outputs "Fixed" if successful or "Remediation failed" if not.

## Usage

1.**DisableDomainCreds-detection.ps1**

   Use as a detection script in Intune Remediation to check if domain credential storage is disabled.

2.**DisableDomainCreds-Remediation.ps1**

   Use as a remediation script in Intune Remediation to enforce the required registry setting if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Disabling domain credential storage is a recommended security practice to reduce the risk of credential theft.

---
