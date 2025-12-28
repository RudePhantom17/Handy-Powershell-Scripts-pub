
# Bloatware Removal

This folder contains scripts and utilities for detecting and removing unwanted pre-installed applications ("bloatware") from Windows devices, primarily for use with Microsoft Intune Remediation or as a standalone utility.

## Contents

- **Bloatware-Removal-Utilityv2.ps1**The main PowerShell script for interactive or silent bloatware removal. Supports both GUI and silent modes, and can remove traditional Win32 apps as well as UWP (modern/metro) apps. Includes advanced features such as system restore point creation, logging, and special handling for certain OEM and security software.
- **Run-Bloatware-Removal-Utility.ps1**Helper script to launch the main utility with recommended parameters.
- **install.ps1**Script to assist with installation or deployment of the utility.
- **BRU-uninstall-helpers/**Folder containing helper files and utilities (such as `streams.exe`) required for some uninstall operations.
- **Readme.md**
  Documentation for usage and customization.

## Features

- Detects and lists installed Win32 and UWP applications.
- Allows selection of apps to remove via GUI or command-line.
- Supports silent removal for automation and Intune Remediation.
- Creates a system restore point before making changes (if enabled).
- Handles special uninstall cases for OEM and security software.
- Cleans up leftover files and registry entries after removal.
- Logs all actions for review and troubleshooting.

## Usage

1. **Review and edit** the script(s) as needed for your environment.
2. **Test** on a non-production device to ensure desired results.
3. **Run interactively** for manual selection, or use the `-silent` switch for automated removal.
4. **Deploy via Intune Remediation** by using the silent mode and customizing the selection file if needed.

## Notes

- Some uninstall operations may require additional helper files found in the `BRU-uninstall-helpers` folder.
- Always test thoroughly before deploying in production.
- For more details, see comments within the scripts and the main project documentation.

---

*Bloatware Removal Utility by Ricky Cobb. For more information, visit [the GitHub project](http://github.com/arcadesdude/BRU).*
