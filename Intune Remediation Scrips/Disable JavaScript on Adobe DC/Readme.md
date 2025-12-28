# Disable JavaScript on Adobe DC

This folder contains PowerShell scripts for detecting and disabling JavaScript in Adobe Acrobat DC via Windows registry settings. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help enforce security best practices by disabling JavaScript in PDF readers.

## Contents

- **detect-java-AdobeDC.ps1**Detection script that checks if JavaScript is disabled in Adobe Acrobat DC by verifying the `bDisableJavaScript` registry value under `HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown`. Returns exit code 0 if compliant, 1 if not.
- **remediate-java-Adobedc.ps1**
  Remediation script that sets the `bDisableJavaScript` registry value to `1` (disabled) for Adobe Acrobat DC, ensuring compliance.

## Usage

1. **detect-java-AdobeDC.ps1**Use as a detection script in Intune Remediation to check if JavaScript is disabled in Adobe Acrobat DC.
2. **remediate-java-Adobedc.ps1**
   Use as a remediation script in Intune Remediation to enforce the required registry setting if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Disabling JavaScript in PDF readers is a recommended security practice to reduce the risk of malicious document exploitation.

---
