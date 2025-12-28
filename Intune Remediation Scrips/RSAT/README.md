# RSAT Installation Scripts for Intune

This folder contains PowerShell scripts for detecting and installing Remote Server Administration Tools (RSAT) features via Microsoft Intune.

## Scripts Overview

### 1. Detect-RSAT.ps1
Detection script that checks if RSAT features are installed properly.

**Purpose:**
- Checks for any missing RSAT features
- Returns appropriate exit codes for Intune reporting
- Used as part of Intune's Proactive Remediation

**Exit Codes:**
- 0: All RSAT features are installed
- 1: One or more features are missing or script encountered an error

### 2. Install-RSAT.ps1
Remediation script that installs missing RSAT features.

**Purpose:**
- Installs any missing RSAT features
- Provides detailed logging
- Handles errors gracefully

**Exit Codes:**
- 0: Installation successful or features already installed
- 1: Installation failed

## Prerequisites

- Windows 10/11 Enterprise or Professional
- Administrative privileges
- Internet connectivity
- Microsoft Intune access

## Intune Setup

1. Navigate to Intune Portal > Reports > Endpoint Analytics > Proactive Remediations
2. Create new Script Package
3. Configure as follows:
   - Name: "RSAT Installation"
   - Detection Script: Upload `Detect-RSAT.ps1`
   - Remediation Script: Upload `Install-RSAT.ps1`
   - Run this script using the logged-on credentials: No
   - Run script in 64-bit PowerShell: Yes
   - Schedule: As needed

## Logging

The installation script logs to:
```
%ProgramData%\Microsoft\IntuneManagementExtension\Logs\RSAT-Install.log
```

## Troubleshooting

1. Check the log file for detailed error messages
2. Common issues:
   - Insufficient permissions
   - Network connectivity problems
   - Windows Update service not running

## Version History

- 1.0 (2024): Initial release
  - Basic detection and installation functionality
  - Logging implementation
  - Error handling

## Support

Contact IT Support for assistance.

## Authors

IT Team
