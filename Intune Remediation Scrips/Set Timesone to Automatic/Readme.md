# Set Timezone to Automatic

This folder contains PowerShell scripts for detecting and remediating the automatic timezone and time synchronization settings on Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to ensure that devices are configured to automatically detect and update their timezone.

## Contents

-**Detect-Timezone_Automatic.ps1 / Detect_Timezone_Automatic.ps1**

  Detection scripts that check if the registry settings for location consent and the timezone auto-update service are set to allow automatic timezone detection. If both registry values are compliant, the script outputs "Compliant" and exits with code 0; otherwise, it outputs "Not Compliant" and exits with code 1.

-**Remediate-Timezone_Automatic.ps1 / Remediate_Timezone_Automatic.ps1**

  Remediation scripts that set the required registry values to enable automatic timezone detection and ensure the timezone auto-update service is enabled. These scripts create or update the necessary registry keys and values for both location consent and the timezone auto-update service.

-**Readme.md**

  This documentation file.

## How It Works

- The detection scripts check:

  -`HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location` for `Value = "Allow"`

  -`HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate` for `start = 3`
- The remediation scripts set these registry values if they are not already compliant.

## Usage

1.**Detection Script**

   Use as a detection script in Intune Remediation to check if automatic timezone is enabled.

2.**Remediation Script**

   Use as a remediation script in Intune Remediation to enforce the required registry settings if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Automatic timezone detection helps ensure accurate time settings, which are critical for authentication, logging, and network operations.

---
