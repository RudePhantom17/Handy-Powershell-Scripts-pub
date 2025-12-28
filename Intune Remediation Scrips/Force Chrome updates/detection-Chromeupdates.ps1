<#
.SYNOPSIS
    Detection script for Chrome update status as part of Intune Remediation.

.DESCRIPTION
    This script checks if Chrome updates are being applied regularly through Google Update (Omaha).
    It's designed to work as a detection script for Microsoft Intune Proactive Remediation.
    
    The script checks two main conditions:
    1. Whether GoogleUpdateTaskMachineUA has run in the last 6 days
    2. Whether update policies are blocking Chrome updates
    
    Returns:
    - Exit code 1 (Non-compliant) if updates haven't run recently or are blocked
    - Exit code 0 (Compliant) if updates are running normally

.NOTES
    Version:        1.0
    Author:         Kane Walsh
    Creation Date:  2025-11-07
    Purpose/Change: Initial script development
    
    Intune Remediation Type: Detection Script
    Required Permissions: System context
    OS Support: Windows 10/11

.EXAMPLE
    .\detection-Chromeupdates.ps1
    Runs the detection script and returns Chrome update compliance status

.OUTPUTS
    String: Status messages about update task execution and policies
    Exit Code: 0 (Compliant) or 1 (Non-compliant)

.LINK
    https://learn.microsoft.com/en-us/mem/intune/fundamentals/proactive-remediations
#>

#Requires -Version 5.1

param(
    [switch]$DryRun
)

# Set strict mode to catch common scripting mistakes
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Configuration
$MinAgeDays = 0
$nonCompliant = $false
$messages = New-Object System.Collections.Generic.List[string]

# DryRun mode: log actions without affecting exit code
if ($DryRun) {
    $messages.Add("=== DryRun Mode: Script is in test mode, exit code will reflect actual compliance status ===")
}

# ======= LOGGING =======
$logRoot = 'C:\ProgramData\IntuneRemediation\ChromeUpdate'
if (-not (Test-Path $logRoot)) { New-Item -ItemType Directory -Path $logRoot -Force -ErrorAction SilentlyContinue | Out-Null }
$log = Join-Path $logRoot 'chrome-update.log'
function Write-Log($msg) { 
    $entry = "[{0}] {1}" -f (Get-Date), $msg
    # Use Add-Content to ensure we append to any existing log (and create it if missing)
    try {
        Add-Content -Path $log -Value $entry -ErrorAction Stop
        return
    } catch {
        # Fallback to user temp if primary fails (useful when running interactively)
        try {
            $alt = Join-Path $env:TEMP 'chrome-update-detection.log'
            Add-Content -Path $alt -Value $entry -ErrorAction SilentlyContinue
        } catch {
            # last resort: write to verbose stream
            Write-Verbose $entry -ErrorAction SilentlyContinue
        }
    }
}

# Log script start
Write-Log "=== Chrome update detection started ==="

# Helper: detect whether Google Chrome is installed on the system
function Test-ChromeInstalled {
    # ===== CHECK 1: Common installation paths (system-wide, 64-bit and 32-bit) =====
    $paths = @(
        'C:\Program Files\Google\Chrome\Application\chrome.exe',
        'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
        "$Env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${Env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
    ) | Select-Object -Unique

    foreach ($p in $paths) { 
        if (Test-Path -LiteralPath $p) { 
            Write-Log "Chrome found at: $p"
            return $true 
        } 
    }

    Write-Log "Chrome not found in standard ProgramFiles paths; checking registry..."

    # ===== CHECK 2: Registry uninstall entries (both 64-bit and 32-bit hives) =====
    $regPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
    )
    
    foreach ($regPath in $regPaths) {
        try {
            $items = Get-ChildItem -Path $regPath -ErrorAction SilentlyContinue
            foreach ($item in $items) {
                try {
                    $props = Get-ItemProperty -Path $item.PSPath -ErrorAction SilentlyContinue
                    $displayName = $props.DisplayName
                    if ($displayName -and $displayName -like '*Google Chrome*') { 
                        Write-Log "Chrome found in registry: DisplayName='$displayName' at '$($item.PSPath)'"
                        return $true 
                    }
                } catch { }
            }
        } catch {
            Write-Log "Error checking registry path $regPath : $($_.Exception.Message)"
        }
    }

    # ===== CHECK 3: Per-user Chrome installations (when run as SYSTEM, check other user profiles) =====
    Write-Log "Chrome not found in HKLM registry; checking user profiles..."
    try {
        $userProfiles = Get-ChildItem -Path 'C:\Users' -Directory -ErrorAction SilentlyContinue
        foreach ($profile in $userProfiles) {
            $appDataPath = Join-Path $profile.FullName 'AppData\Local\Google\Chrome\Application\chrome.exe'
            if (Test-Path -LiteralPath $appDataPath) {
                Write-Log "Chrome found in user profile: $appDataPath"
                return $true
            }
        }
    } catch {
        Write-Log "Error checking user profiles: $($_.Exception.Message)"
    }

    # ===== CHECK 4: Last resort - check if Google Update (Omaha) is installed =====
    # If Omaha is present, Chrome is likely installed too
    Write-Log "Chrome not found in standard locations; checking for Google Update (Omaha)..."
    $omahaPath = 'C:\Program Files (x86)\Google\Update\GoogleUpdate.exe'
    if (Test-Path -LiteralPath $omahaPath) {
        Write-Log "Google Update (Omaha) found; assuming Chrome is installed"
        return $true
    }

    # Chrome not found anywhere
    Write-Log "Chrome installation not detected in ProgramFiles, registry, user profiles, or Google Update"
    return $false
}

# If Chrome is not installed, no remediation required -> COMPLIANT
if (-not (Test-ChromeInstalled)) {
    $messages.Add('Google Chrome not detected on this device; no update required.')
    # Write messages to log and to host
    if ($messages.Count -gt 0) { $messages | ForEach-Object { Write-Log $_ }; $messages | Out-String | Write-Host }
    Write-Log "=== RESULT: COMPLIANT (Exit Code 0) ==="
    Write-Host "=== RESULT: COMPLIANT (Exit Code 0) ===" -ForegroundColor Green
    exit 0
}

# 1) Check whether update policy would block updates
try {
    $policyPath = 'HKLM:\SOFTWARE\Policies\Google\Update'
    $updateDefault = (Get-ItemProperty -Path $policyPath -ErrorAction Stop).UpdateDefault
    if ($updateDefault -eq 0) {
        $messages.Add("Policy UpdateDefault=0 (auto-updates disabled).")
        $nonCompliant = $true
    } else {
        $messages.Add("Policy UpdateDefault=$updateDefault (auto-updates allowed).")
    }
} catch {
    # No policy set -> default behavior (auto-update allowed)
    $messages.Add("No update policy found (default behavior: auto-updates allowed).")
}

# 2) Check last run time of GoogleUpdate UA task using schtasks
Write-Log "Checking scheduled tasks via schtasks.exe"
$taskCheckCompleted = $false
try {
    # Use schtasks to avoid potential ScheduledTasks module issues in SYSTEM context
    Write-Log "Executing: schtasks.exe /query /fo CSV /v"
    $schtasksOutput = schtasks.exe /query /fo CSV /v 2>&1
    Write-Log "schtasks.exe returned $($schtasksOutput.Count) line(s)"
    
    if (-not $schtasksOutput -or $schtasksOutput.Count -eq 0) {
        $messages.Add("schtasks returned no output or failed to run.")
        $messages.Add("No GoogleUpdateTaskMachineUA task found.")
        Write-Log "schtasks output was empty - marking NON-COMPLIANT"
        $nonCompliant = $true
        $taskCheckCompleted = $true
    } else {
        Write-Log "Attempting to parse schtasks CSV output..."
        # Parse CSV output and look for GoogleUpdate UA task(s)
            # Use @() to force array wrapping to avoid Count issues with single objects
            $csv = @(ConvertFrom-Csv -InputObject $schtasksOutput -ErrorAction Stop)
        Write-Log "CSV parsing successful, found $($csv.Count) task(s)"
        
            $uaRows = @($csv | Where-Object { $_.TaskName -like '*GoogleUpdateTaskMachineUA*' -or $_.TaskName -like '*GoogleUpdateTaskMachineCore*' -or $_.TaskName -like '*GoogleUpdaterTaskSystem*' })
        Write-Log "Filtered for GoogleUpdate tasks, found $($uaRows.Count) matching task(s)"
        
            if (-not $uaRows -or $uaRows.Count -eq 0) {
            $messages.Add("No GoogleUpdateTaskMachineUA task found.")
            Write-Log "GoogleUpdateTaskMachineUA task not found - marking NON-COMPLIANT"
            $nonCompliant = $true
            $taskCheckCompleted = $true
        } else {
            $messages.Add("Found GoogleUpdateTaskMachineUA scheduled task(s).")
            $latest = $null
            foreach ($r in $uaRows) {
                $taskName = $r.TaskName
                Write-Log "Processing task: $taskName"
                $lastRunRaw = $null
                # Different locales/versions may use different header names; try a few common fields
                if ($r.PSObject.Properties.Name -contains 'Last Run Time') { $lastRunRaw = $r.'Last Run Time' }
                elseif ($r.PSObject.Properties.Name -contains 'LastRunTime') { $lastRunRaw = $r.LastRunTime }
                elseif ($r.PSObject.Properties.Name -contains 'Last Run') { $lastRunRaw = $r.'Last Run' }

                Write-Log "Task '$taskName' LastRun value: '$lastRunRaw'"

                if ($lastRunRaw -and $lastRunRaw -ne '' -and $lastRunRaw -ne 'N/A') {
                    try {
                        $dt = [datetime]::Parse($lastRunRaw)
                        $messages.Add([string]::Format("  Task '{0}' last ran: {1:g}", $taskName, $dt))
                        if (-not $latest -or $latest -lt $dt) { $latest = $dt }
                    } catch {
                        $messages.Add([string]::Format("  Task '{0}' has unparsable LastRun value: '{1}'", $taskName, $lastRunRaw))
                        Write-Log "Failed to parse datetime for task '$taskName' : $($_.Exception.Message)"
                    }
                } else {
                    $messages.Add([string]::Format("  Task '{0}' has no run history.", $taskName))
                    Write-Log "Task '$taskName' has no run history (empty/N/A value)"
                }
            }

            if (-not $latest) {
                $messages.Add("UA task has never run.")
                Write-Log "No task has run history - marking NON-COMPLIANT"
                $nonCompliant = $true
            } elseif ($latest -lt (Get-Date).AddDays(-$MinAgeDays)) {
                $messages.Add(("UA task last ran {0:g}, older than {1} day(s) - NON-COMPLIANT." -f $latest, $MinAgeDays))
                Write-Log "Task last run ($latest) is older than $MinAgeDays days - marking NON-COMPLIANT"
                $nonCompliant = $true
            } else {
                $messages.Add(("UA task last ran {0:g}, within {1} day(s) - COMPLIANT." -f $latest, $MinAgeDays))
                Write-Log "Task last run ($latest) is within $MinAgeDays days - COMPLIANT"
            }
            $taskCheckCompleted = $true
        }
    }
} catch {
    $messages.Add([string]::Format("Failed to query Scheduled Tasks via schtasks: {0}", $_.Exception.Message))
    Write-Log "Exception during schtasks check: $($_.Exception.Message) | StackTrace: $($_.Exception.StackTrace)"
    $nonCompliant = $true
    $taskCheckCompleted = $true
}

# Safety check: if task check didn't complete for any reason, mark non-compliant
if (-not $taskCheckCompleted) {
    Write-Log "Task check did not complete - applying safety check, marking NON-COMPLIANT"
    $nonCompliant = $true
}

# Ensure all messages are written to the log before reporting status
if ($messages.Count -gt 0) { $messages | ForEach-Object { Write-Log $_ }; $messages | Out-String | Write-Host }

# Final status
if ($nonCompliant) {
    Write-Host "=== RESULT: NON-COMPLIANT (Exit Code 1) ===" -ForegroundColor Red
    exit 1
} else {
    Write-Host "=== RESULT: COMPLIANT (Exit Code 0) ===" -ForegroundColor Green
    exit 0
}
