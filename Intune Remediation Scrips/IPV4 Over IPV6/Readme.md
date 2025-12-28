# IPV4 Over IPV6

This folder contains PowerShell scripts for detecting and configuring Windows networking to prioritize IPv4 over IPv6 by modifying the appropriate registry settings. These scripts are intended for use with Microsoft Intune Remediation or as standalone utilities to enforce network protocol preferences on managed devices.

## Contents

-**Detection.ps1**

  Detection script that checks if the registry value `DisabledComponents` under `HKLM:\SYSTEM\CurrentControlSet\Services\tcpip6\Parameters` is set to prioritize IPv4 over IPv6. Returns a non-compliant exit code if remediation is needed.

-**Remeditate.ps1**

  Remediation script that sets the `DisabledComponents` registry value to `0x20` (DWORD) under `HKLM:\SYSTEM\CurrentControlSet\Services\tcpip6\Parameters`, which configures Windows to prefer IPv4 over IPv6.

## Usage

1.**Detection.ps1**

   Use as a detection script in Intune Remediation to check if IPv4 is prioritized over IPv6.

2.**Remeditate.ps1**

   Use as a remediation script in Intune Remediation to set the required registry value if the detection script finds non-compliance.

## Notes

- These scripts modify registry settings under `HKLM` and require administrative privileges.
- Always test scripts in a non-production environment before wide deployment.
- Setting `DisabledComponents` to `0x20` is a Microsoft-recommended method to prefer IPv4 over IPv6 without fully disabling IPv6.

---
