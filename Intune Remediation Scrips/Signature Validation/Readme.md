# Signature Validation

This folder contains PowerShell scripts for detecting and remediating the signature validation configuration on Windows devices. These scripts are designed to address the Microsoft vulnerability [CVE-2013-3900](https://msrc.microsoft.com/update-guide/vulnerability/CVE-2013-3900) by ensuring the `EnableCertPaddingCheck` registry value is set, which enables stricter signature validation for executable files.

## Contents

- **Detect_Signature_Validation.ps1**Detection script that checks for the presence of the required registry paths under both standard and Wow6432Node locations. If the paths exist, the script outputs "Compliant" and exits with code 0; otherwise, it outputs "Not Compliant" and exits with code 1.
- **Remediate_Signature_Validation.ps1**
  Remediation script that creates the necessary registry paths (if missing) and sets the `EnableCertPaddingCheck` value to `1` under both standard and Wow6432Node locations. This enforces the stricter signature validation required to mitigate CVE-2013-3900.

## Usage

1. **Detect_Signature_Validation.ps1**Use as a detection script in Intune Remediation to check if signature validation is properly configured.
2. **Remediate_Signature_Validation.ps1**
   Use as a remediation script in Intune Remediation to enforce the required registry settings if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Enabling `EnableCertPaddingCheck` is a recommended security measure to protect against certain executable file vulnerabilities.

---
