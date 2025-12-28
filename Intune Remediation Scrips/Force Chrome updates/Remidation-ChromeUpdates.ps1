<#
.SYNOPSIS
    Remediation script to force Chrome updates via Intune Remediation.

.DESCRIPTION
    This script forces Chrome updates by triggering Google Update (Omaha) services and tasks.
    It's designed to work as a remediation script for Microsoft Intune Proactive Remediation.
    
    The script performs several actions:
    1. Triggers Google Update (Omaha) "Update Applications" cycle
    2. Optionally force-closes user Chrome for urgent rollouts
    3. Optionally starts a hidden Chrome instance to finalize updates
    
    The script includes configurable parameters for controlling update behavior
    and comprehensive logging of all operations.

.NOTES
    Version:        1.0
    Author:         Kane Walsh
    Creation Date:  2025-11-07
    Purpose/Change: Initial script development
    
    Intune Remediation Type: Remediation Script
    Required Permissions: System context
    OS Support: Windows 10/11
    
    Important:
    - Script runs as SYSTEM
    - Hidden restart uses temp profile to avoid SYSTEM profile pollution
    - For user notifications, use Chrome enterprise policies via Intune

.EXAMPLE
    .\Remidation-ChromeUpdates.ps1
    Runs the remediation script to force Chrome updates

.OUTPUTS
    Detailed logging to C:\ProgramData\Intune\ChromeUpdate\chrome-update.log
    Exit Code: 0 (Success) or 1 (Failure)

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

# ======= URGENCY & RESTART CONTROLS =======
$ForceClose = $false                            # set $true during zero-day waves
$RestartHidden = $true                           # start a hidden Chrome as SYSTEM
$RestartHiddenDurationMinutes = 10               # close hidden instance after this many minutes
$GraceSecondsBeforeKill = 60                     # time to wait for graceful close of user Chrome

# ======= LOGGING =======
$logRoot = 'C:\ProgramData\IntuneRemediation\ChromeUpdate'
if (-not (Test-Path $logRoot)) { New-Item -ItemType Directory -Path $logRoot -Force -ErrorAction SilentlyContinue | Out-Null }
$log = Join-Path $logRoot 'chrome-update.log'
function Write-Log($msg) {
    $entry = "[{0}] {1}" -f (Get-Date), $msg
    try {
        Add-Content -Path $log -Value $entry -ErrorAction Stop
        return
    } catch {
        try {
            $alt = Join-Path $env:TEMP 'chrome-update-remediation.log'
            Add-Content -Path $alt -Value $entry -ErrorAction SilentlyContinue
            return
        } catch {
            Write-Verbose $entry -ErrorAction SilentlyContinue
        }
    }
}

# ======= OPTIONAL POLICY GUARD (prefer managing via policy) =======
$ForceEnablePolicy = $false   # if true, sets HKLM:\SOFTWARE\Policies\Google\Update\UpdateDefault=1

function Start-GoogleUpdateServices {
    Write-Log "Enter Start-GoogleUpdateServices"
    foreach ($svc in 'gupdate','gupdatem') {
        try { Start-Service -Name $svc -ErrorAction SilentlyContinue } catch { }
    }
    Write-Log "Exit Start-GoogleUpdateServices"
}

function Invoke-GoogleUpdateUA {
    Write-Log "Enter Invoke-GoogleUpdateUA"
    # UA scheduled tasks (names can include random suffixes)
    $uaTasks = Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like 'GoogleUpdateTaskMachineUA*' }
    if ($uaTasks) {
        Write-Log ([string]::Format("Found {0} GoogleUpdateTaskMachineUA task(s)", ($uaTasks | Measure-Object).Count))
        foreach ($t in $uaTasks) {
            try {
                Write-Log ([string]::Format("Attempting to start scheduled task: {0}{1}", $t.TaskPath, $t.TaskName))
                Start-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -ErrorAction SilentlyContinue
                Write-Log ([string]::Format("Started task: {0}{1}", $t.TaskPath, $t.TaskName))
            } catch {
                Write-Log ([string]::Format("Failed to start task {0}: {1}", $t.TaskName, $_.Exception.Message))
            }
        }
    } else {
        Write-Log "No GoogleUpdateTaskMachineUA task found."
    }

    # Fallback: call GoogleUpdate.exe /ua directly (Omaha on-demand update)
    $candidates = @(
        'C:\Program Files (x86)\Google\Update\GoogleUpdate.exe',
        'C:\Program Files\Google\Update\GoogleUpdate.exe',
        "$Env:LocalAppData\Google\Update\GoogleUpdate.exe"
    ) | Select-Object -Unique

    # For each candidate, attempt to run GoogleUpdate.exe and wait briefly for it to finish
    foreach ($exe in $candidates) {
        try {
            $exists = Test-Path -LiteralPath $exe
        } catch { $exists = $false }
        Write-Log ([string]::Format("Candidate GoogleUpdate path: {0} Exists={1}", $exe, $exists))
        if ($exists) {
            Write-Log "Invoking GoogleUpdate.exe (ua) via: $exe"
            try {
                $p = Start-Process -FilePath $exe -ArgumentList '/ua','/installsource','scheduler' -WindowStyle Hidden -PassThru -ErrorAction Stop
                Write-Log ([string]::Format("Started GoogleUpdate process PID={0}", $p.Id))
                # Wait up to 30s for the process to exit so we don't hang forever
                try {
                    $waitRes = $p | Wait-Process -Timeout 30 -ErrorAction SilentlyContinue
                    if ($waitRes) { Write-Log ([string]::Format("GoogleUpdate.exe PID {0} exited within timeout", $p.Id)) }
                    else { Write-Log ([string]::Format("GoogleUpdate.exe PID {0} did not exit within timeout", $p.Id)) }
                } catch {
                    Write-Log ([string]::Format("Error waiting for GoogleUpdate.exe PID {0}: {1}", $p.Id, $_.Exception.Message))
                }
            } catch {
                Write-Log ([string]::Format("Failed to start GoogleUpdate.exe at {0}: {1}", $exe, $_.Exception.Message))
            }
        }
    }
    Write-Log "Exit Invoke-GoogleUpdateUA"
}

function Close-Chrome-GracefullyAndForce {
    Write-Log "Enter Close-Chrome-GracefullyAndForce"
    $procs = Get-Process chrome -ErrorAction SilentlyContinue
    if (-not $procs) { Write-Log "No running chrome.exe processes found."; return }

    Write-Log "Requesting graceful close for $($procs.Count) chrome.exe process(es)…"
    foreach ($p in $procs) { try { $null = $p.CloseMainWindow() } catch {} }

    $end = (Get-Date).AddSeconds($GraceSecondsBeforeKill)
    do {
        Start-Sleep -Seconds 2
        $procs = Get-Process chrome -ErrorAction SilentlyContinue
        if (-not $procs) { break }
    } while ((Get-Date) -lt $end)

    $procs = Get-Process chrome -ErrorAction SilentlyContinue
    if ($procs) {
        Write-Log "Force‑killing $($procs.Count) remaining chrome.exe process(es)…"
        foreach ($p in $procs) {
            try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch { Write-Log "Failed to kill PID $($p.Id): $($_.Exception.Message)" }
        }
    }
    Write-Log "User Chrome closed."
    Write-Log "Exit Close-Chrome-GracefullyAndForce"
}

function Get-AllChromeExePaths {
    Write-Log "Enter Get-AllChromeExePaths"
    $foundPaths = @()
    
    # Check standard installation paths
    $paths = @(
        "$Env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "$Env:ProgramFiles(x86)\Google\Chrome\Application\chrome.exe"
    )
    
    foreach ($p in $paths) {
        if (Test-Path $p) {
            $foundPaths += $p
            Write-Log "Found Chrome at: $p"
        }
    }
    
    # Also check per-user installations
    try {
        $userProfiles = Get-ChildItem -Path 'C:\Users' -Directory -ErrorAction SilentlyContinue
        foreach ($profile in $userProfiles) {
            $appDataPath = Join-Path $profile.FullName 'AppData\Local\Google\Chrome\Application\chrome.exe'
            if (Test-Path $appDataPath) {
                # Only add if not already found (avoid duplicates)
                if ($foundPaths -notcontains $appDataPath) {
                    $foundPaths += $appDataPath
                    Write-Log "Found Chrome in user profile: $appDataPath"
                }
            }
        }
    } catch {
        Write-Log "Error checking user profiles for Chrome: $($_.Exception.Message)"
    }
    
    Write-Log "Get-AllChromeExePaths found $($foundPaths.Count) installation(s)"
    return $foundPaths
}

function Start-HiddenChromeWithTempProfile {
    param([string]$ChromeExe, [int]$Minutes = 10)

    Write-Log "Enter Start-HiddenChromeWithTempProfile (ChromeExe=$ChromeExe, Minutes=$Minutes)"

    $tempProfile = Join-Path $logRoot ("TempProfile_{0:yyyyMMdd_HHmmss}" -f (Get-Date))
    New-Item -ItemType Directory -Path $tempProfile -Force | Out-Null

    # Launch hidden Chrome with a unique user-data-dir so we can identify/kill it later.
    # Add no-first-run flags to avoid UI/setup prompts. Headless/new is optional; WindowStyle Hidden suffices.
    $chromeArgs = @(
        "--user-data-dir=$tempProfile",
        "--no-first-run",
        "--no-default-browser-check"
    )

    Write-Log "Starting hidden Chrome with temp profile: $tempProfile"
    Start-Process -FilePath $ChromeExe -ArgumentList $chromeArgs -WindowStyle Hidden -ErrorAction SilentlyContinue

    # Wait for requested duration
    $waitSeconds = [Math]::Max(60, ($Minutes * 60))
    Write-Log "Hidden Chrome running for $Minutes minute(s)…"
    Start-Sleep -Seconds $waitSeconds

    # Kill only the hidden instance(s) using this temp profile (match command line)
    try {
        $procs = Get-CimInstance Win32_Process -Filter "Name='chrome.exe'"
        $toKill = $procs | Where-Object { $_.CommandLine -like "*$tempProfile*" }
        if ($toKill) {
            Write-Log "Closing hidden Chrome instance(s) ($($toKill.Count)) tied to temp profile."
            foreach ($p in $toKill) {
                try { Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop } catch { Write-Log "Failed to kill PID $($p.ProcessId): $($_.Exception.Message)" }
            }
        } else {
            Write-Log "No hidden Chrome instance found to close (perhaps already exited)."
        }
    } catch {
        Write-Log "Failed to enumerate/close hidden Chrome: $($_.Exception.Message)"
    }

    # Clean up temp profile
    try { Remove-Item -Path $tempProfile -Recurse -Force -ErrorAction SilentlyContinue } catch {}
    Write-Log "Hidden Chrome closed and temp profile removed."
    Write-Log "Exit Start-HiddenChromeWithTempProfile"
}

try {
    Write-Log "=== Chrome update remediation started ==="
    
    if ($DryRun) {
        Write-Output "=========================================="
        Write-Output "=== DryRun Mode: Script is in test mode ==="
        Write-Output "=========================================="
        Write-Log "DryRun Mode ENABLED - no actual changes will be made"
    }

    # Optional: ensure policy allows updates (recommended to manage via policy instead)
    if ($ForceEnablePolicy) {
        if ($DryRun) {
            Write-Log "[DRYRUN] Would set: HKLM:\SOFTWARE\Policies\Google\Update\UpdateDefault=1"
            Write-Output "[DRYRUN] Would configure: Enable Chrome auto-updates via policy"
        } else {
            try {
                $policyPath = 'HKLM:\SOFTWARE\Policies\Google\Update'
                if (-not (Test-Path $policyPath)) { New-Item -Path $policyPath -Force | Out-Null }
                New-ItemProperty -Path $policyPath -Name 'UpdateDefault' -PropertyType DWord -Value 1 -Force | Out-Null
                Write-Log "Set $policyPath\UpdateDefault=1"
            } catch { Write-Log ("Failed to set UpdateDefault policy: {0}" -f $_.Exception.Message) }
        }
    }

    # 1) Start Omaha services and trigger Update Applications cycle
    if ($DryRun) {
        Write-Log "[DRYRUN] Would start Google Update services (gupdate, gupdatem)"
        Write-Log "[DRYRUN] Would invoke GoogleUpdateTaskMachineUA scheduled task"
        Write-Log "[DRYRUN] Would invoke GoogleUpdate.exe /ua /installsource scheduler"
        Write-Output "[DRYRUN] Would trigger: Google Update (Omaha) cycle"
    } else {
        Write-Log "About to start Omaha services"
        Start-GoogleUpdateServices
        Write-Log "Start-GoogleUpdateServices completed"

        Write-Log "About to invoke Google Update (Invoke-GoogleUpdateUA)"
        Invoke-GoogleUpdateUA
        Write-Log "Invoke-GoogleUpdateUA completed"
    }

    # 2) For urgent waves, close user Chrome so the update can finalize immediately
    if ($ForceClose) {
        if ($DryRun) {
            Write-Log "[DRYRUN] ForceClose ENABLED. Would close user Chrome (grace=$GraceSecondsBeforeKill s)"
            Write-Output "[DRYRUN] Would terminate: All chrome.exe processes (graceful timeout, then force)"
        } else {
            Write-Log "ForceClose ENABLED. Closing user Chrome (grace=$GraceSecondsBeforeKill s)…"
            Close-Chrome-GracefullyAndForce
            Start-Sleep -Seconds 10      # brief window for file swaps
        }
    } else {
        Write-Log "ForceClose DISABLED. Update will finalize on next user relaunch."
    }

    # 3) Optionally start a hidden Chrome and close it after N minutes
    # Note: when running as SYSTEM (Intune), starting interactive processes can hang or fail
    if ($RestartHidden) {
        if ($DryRun) {
            Write-Log "[DRYRUN] Would start hidden Chrome with temp profile for $RestartHiddenDurationMinutes minute(s)"
            Write-Output "[DRYRUN] Would execute: Hidden Chrome instance(s) for update finalization"
            Write-Log "[DRYRUN] Would wait $RestartHiddenDurationMinutes minute(s) then terminate hidden instance(s)"
        } else {
            $chromeExes = Get-AllChromeExePaths
            if ($chromeExes -and $chromeExes.Count -gt 0) {
                # Detect SYSTEM context and avoid launching interactive/hidden Chrome from Session 0
                if ($env:USERNAME -eq 'SYSTEM' -or $env:UserName -eq 'SYSTEM') {
                    Write-Log "Running as SYSTEM — skipping hidden Chrome start for all $($chromeExes.Count) installation(s) (cannot reliably start interactive process from Session 0)."
                    Write-Log "To perform an interactive restart, create a scheduled task to run in the user session or run remediation outside SYSTEM context."
                } else {
                    Write-Log "Starting hidden Chrome for finalization across $($chromeExes.Count) installation(s)"
                    foreach ($chromeExe in $chromeExes) {
                        Write-Log "Processing Chrome installation: $chromeExe"
                        try {
                            Start-HiddenChromeWithTempProfile -ChromeExe $chromeExe -Minutes $RestartHiddenDurationMinutes
                        } catch {
                            Write-Log "Error starting hidden Chrome at $chromeExe : $($_.Exception.Message)"
                        }
                    }
                    Write-Log "All Chrome installations processed"
                }
            } else {
                Write-Log "No Chrome installations found; skipping hidden restart."
            }
        }
    } else {
        Write-Log "Hidden restart disabled."
    }

    Write-Log "=== Chrome update remediation completed ==="
    
    if ($DryRun) {
        Write-Output "=========================================="
        Write-Output "=== RESULT: Script would succeed (Exit 0) ==="
        Write-Output "=========================================="
    }
    
    exit 0
}
catch {
    Write-Log ("Remediation failed: {0}" -f $_.Exception.Message)
    
    if ($DryRun) {
        Write-Output "[DRYRUN] Caught error (would exit 1)"
    }
    
    exit 1
}