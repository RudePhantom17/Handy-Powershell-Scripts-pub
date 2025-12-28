# Windows Copilot Button Remediation Scripts

This package contains Intune Remediation Scripts to manage the visibility of the Windows Copilot button in the taskbar. The scripts can be deployed via Microsoft Intune to automatically hide the Copilot button on managed devices.

## Contents

- `Detection.ps1`: Checks if the Copilot button is hidden
- `fix.ps1`: Hides the Copilot button if visible
- `README.md`: This documentation file

## How It Works

### Detection Script

The detection script (`Detection.ps1`) checks the following registry location:

```
HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced
Value: ShowCopilotButton
```

Exit codes:

- `0`: Compliant (Copilot button is hidden)
- `1`: Non-compliant (Copilot button is visible or registry value doesn't exist)

### Remediation Script

The remediation script (`fix.ps1`) runs when the detection script reports non-compliance. It:

1. Creates the registry key if it doesn't exist
2. Sets the `ShowCopilotButton` value to `0` to hide the button
3. Provides logging output for troubleshooting

## Setup Instructions

### In Microsoft Intune

1. Go to **Devices** > **Remediation** > **Create Script Package**
2. Enter a name (e.g., "Hide Windows Copilot Button")
3. Upload `Detection.ps1` as the detection script
4. Upload `fix.ps1` as the remediation script
5. Configure additional settings:
   - Run this script using the logged-on credentials: **Yes**
   - Enforce script signature check: **No**
   - Run script in 64-bit PowerShell: **Yes**

### Assignment

1. Create an assignment for the script package
2. Select your target device groups
3. Schedule how often the script should run (recommended: Daily)

## Troubleshooting

- Check Intune Management Extension logs on the client
- Review script output in Intune portal
- Verify registry permissions for user context
- Ensure scripts are running in 64-bit PowerShell

## Requirements

- Windows 10/11 devices
- Microsoft Intune management
- User context execution (HKCU registry hive)
