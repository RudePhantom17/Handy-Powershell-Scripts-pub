# SDP Detection Script

This folder contains PowerShell scripts and utilities for deploying, scheduling, and removing the ServiceDesk Plus (SDP) SelfScan agent on Windows devices. These scripts are intended for use with Microsoft Intune Remediation or as standalone tools to automate the installation, execution, and management of the SDP SelfScan agent for device discovery and compliance.

## Contents

- **SelfScan.exe**The SDP SelfScan agent executable, used for device scanning and reporting.
- **run.ps1**Script to execute `SelfScan.exe` with the required API key and server parameters.
- **install.ps1**Script to copy `SelfScan.exe` and `run.ps1` to the target location (`C:\Program Files\SDP discovery`) and prepare for scheduled execution.
- **scan_scheduler_windows.PS1**Script to schedule a daily Windows Task for running the SelfScan agent from the user's profile directory. Randomizes the run time within a specified window.
- **scan_scheduler_windowsV2.PS1**Similar to the above, with minor variations in logic or parameters.
- **scan_scheduler_windowsV3.ps1**Improved version that ensures the agent is placed in `C:\Program Files\sdpod_agent`, downloads the executable if missing, and schedules a hidden daily task as SYSTEM. Removes any existing task before creating a new one.
- **Remove.ps1**Script to unregister and remove the scheduled SelfScan task from the system.
- **Readme.md**
  This documentation file.

## Usage

1. **Install the agent**

   - Run `install.ps1` to copy the necessary files to the target directory.
   - Use one of the `scan_scheduler_windows*.ps1` scripts to create a scheduled task that runs the agent daily at a randomized time.
2. **Run the agent manually**

   - Execute `run.ps1` to trigger a scan and report to the SDP server.
3. **Remove the agent/task**

   - Run `Remove.ps1` to unregister the scheduled task.

## Notes

- The scripts randomize the scheduled scan time to distribute network load.
- The agent and scripts are designed to be hidden from end users for compliance and security.
- Always test scripts in a non-production environment before wide deployment.
- Update the API key and server URL in the scripts as required for your environment.

---
