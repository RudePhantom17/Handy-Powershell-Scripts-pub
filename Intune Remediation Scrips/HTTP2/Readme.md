# HTTP2

This folder contains PowerShell scripts for detecting and remediating HTTP/2 protocol settings on Windows devices via the registry. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to help enforce network protocol best practices by disabling HTTP/2 support if required.

## Contents

-**HTTP2Detection.ps1**

  Detection script that checks if the registry values `EnableHttp2Tls` and `EnableHttp2Cleartext` are set to `0` under `HKLM:\SYSTEM\CurrentControlSet\Services\HTTP\Parameters`. If both values are set correctly, the script outputs a success message and exits with code 0; otherwise, it outputs which keys are incorrect and exits with code 1.

-**HTTP2Remediaton.ps1**

  Remediation script that creates or sets the `EnableHttp2Tls` and `EnableHttp2Cleartext` registry values to `0` under the same registry path. After setting the values, it verifies the changes and outputs a summary message.

## Usage

1.**HTTP2Detection.ps1**

   Use as a detection script in Intune Remediation to check if HTTP/2 is disabled via the required registry settings.

2.**HTTP2Remediaton.ps1**

   Use as a remediation script in Intune Remediation to enforce the required registry settings if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Disabling HTTP/2 may be required for compatibility or security reasons in some enterprise environments.

---
