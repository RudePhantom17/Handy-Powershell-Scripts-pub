# Chrome Updates Force Remediation

This folder contains PowerShell scripts for detecting and forcing Chrome updates on Windows systems. These scripts are designed for use with Microsoft Intune Remediation to ensure Chrome browsers are kept up-to-date, especially important during security-critical update waves.

## Contents

-**detection-Chromeupdates.ps1**

  Detection script that checks Chrome update status by monitoring Google Update (Omaha) task execution and update policies. Returns exit code 1 if updates haven't run recently or are blocked by policy, or exit code 0 if compliant.

-**Remidation-ChromeUpdates.ps1**

  Remediation script that forces Chrome updates by triggering Google Update services and tasks. Includes options for forcing Chrome to close for urgent updates and running a temporary instance to finalize updates.

## Usage

1.**Detection Script** (`detection-Chromeupdates.ps1`)
   - Checks if GoogleUpdateTaskMachineUA has run in the last 6 days
   - Verifies update policies aren't blocking updates
   - Returns exit code 1 if updates needed (non-compliant)
   - Returns exit code 0 if up-to-date (compliant)
   - Includes detailed status logging

2.**Remediation Script** (`Remidation-ChromeUpdates.ps1`)
   - Automatically triggered when detection script finds updates needed
   - Starts Google Update services
   - Triggers Update Applications cycle
   - Optional: Forces Chrome to close for immediate updates
   - Optional: Runs temporary Chrome instance to finalize updates
   - Includes comprehensive logging
   - Returns exit code 0 on successful update trigger
   - Returns exit code 1 on failure

## Configuration Options

The remediation script includes several configurable parameters:

- `$ForceClose`: When true, forces Chrome to close for immediate updates
- `$RestartHidden`: When true, starts a hidden Chrome instance to finalize updates
- `$RestartHiddenDurationMinutes`: How long to run the hidden instance
- `$GraceSecondsBeforeKill`: Grace period before force-closing Chrome

## Notes

- Scripts run as SYSTEM in Intune context
- Hidden restart uses a temporary profile to avoid SYSTEM profile pollution
- For user notifications about relaunching Chrome, use Chrome enterprise policies via Intune
- Logging is stored in C:\ProgramData\Intune\ChromeUpdate