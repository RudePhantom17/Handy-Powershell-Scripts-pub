
# Disable JavaScript and Flash in All Adobe Reader Products

This folder contains PowerShell scripts for detecting and remediating the use of JavaScript and Flash in all supported Adobe Reader and Acrobat products on Windows devices. These scripts are designed for use with Microsoft Intune Remediation or as standalone utilities to help enforce security best practices by disabling potentially vulnerable features.

## Contents

- **detect-java-flash-Adobe.ps1**

  Detection script that checks registry settings for all supported versions of Adobe Reader and Acrobat (including 32-bit and 64-bit, DC, and 11.x). It verifies that JavaScript is disabled and Flash is not enabled. The script returns a success exit code if all settings are compliant, or a failure exit code if remediation is needed.

  **Recent changes:**

  - Improved detection logic for both 32-bit and 64-bit registry paths.
  - Checks for the presence of registry keys and values for all relevant Adobe product versions.
  - Ensures all registry values are checked for compliance before returning success.
- **remediate-java-flash-Adobe..ps1**

  Remediation script that sets the appropriate registry values to disable JavaScript (`bDisableJavaScript = 1`) and Flash (`bEnableFlash = 0`) for all detected Adobe Reader and Acrobat installations. It covers both 32-bit and 64-bit registry paths and all relevant product versions.

  **Recent changes:**

  - Ensures registry paths exist before setting values.
  - Applies settings for both 32-bit and 64-bit installations, including DC and 11.x versions.
  - Adds logging of all changes to a log file in the Intune Management Extension logs directory.

## Usage

1. **detect-java-flash-Adobe.ps1**

   Use as a detection script in Intune Remediation to check if JavaScript and Flash are disabled in all Adobe Reader/Acrobat products.
2. **remediate-java-flash-Adobe..ps1**

   Use as a remediation script in Intune Remediation to enforce the required registry settings if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` for both 32-bit and 64-bit installations.
- Always test scripts in a non-production environment before wide deployment.
- Scripts are intended for enterprise environments where disabling JavaScript and Flash in PDF readers is a security requirement.
- The remediation script logs all changes to `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\AdobeRemediation.log`.

---
