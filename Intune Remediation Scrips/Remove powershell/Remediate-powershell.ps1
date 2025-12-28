<#
.SYNOPSIS
    Remediation script to remove PowerShell executable from specific package cache GUID folder.

.DESCRIPTION
    Removes pwsh.exe and the containing package cache folder at:
    C:\ProgramData\Package Cache\{1285c164-e6ee-4760-9700-53b6d5151739}

    The script will attempt to:
      - locate pwsh.exe under the target folder
      - stop any running processes that use that exact executable
      - take ownership / adjust ACLs if required
      - delete the executable and the package cache folder
      - remove the corresponding Uninstall registry entries (both 64-bit and 32-bit hives)

    Safe execution:
      - The script supports a -DryRun switch which logs actions without making changes.

.PARAMETER DryRun
    When present, the script will only log the actions it would take.

.NOTES
    Exit codes:
      0 = success (removed or nothing to remove)
      1 = failure (errors occurred)
#>

param(
    [switch]$DryRun
)


Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Intune-friendly logging: write to stdout and to a log file under ProgramData so Intune logs can collect it.
$logDir = Join-Path $env:ProgramData 'IntuneRemediation\RemovePowerShell'
if (-not (Test-Path $logDir)) {
    New-Item -Path $logDir -ItemType Directory -Force | Out-Null
}
$logFile = Join-Path $logDir "Remediate-powershell-$(Get-Date -Format yyyyMMdd_HHmmss).log"

function Write-RemediationLog {
    param([string]$Message)
    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $line = "[$ts] $Message"
    try {
        Add-Content -Path $logFile -Value $line -ErrorAction SilentlyContinue
    } catch { }
    Write-Output $line
}

# Target paths
$targetFolder = 'C:\ProgramData\Package Cache\{1285c164-e6ee-4760-9700-53b6d5151739}'
$guid = '{1285c164-e6ee-4760-9700-53b6d5151739}'
$didWork = $false

# Intune runs scripts as SYSTEM; ensure script is non-interactive and logs to ProgramData

try {
    $isDryRun = [bool]$DryRun
    Write-RemediationLog "Starting remediation script (DryRun=$isDryRun)"

    if (-not (Test-Path -Path $targetFolder)) {
        Write-RemediationLog "Target folder not present: $targetFolder. Nothing to do."
        exit 0
    }

    # Prepare registry uninstall paths for this package GUID
    $regPaths = @(
        "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\$guid",
        "HKLM:\\SOFTWARE\\Wow6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\$guid"
    )

    # Try MSI uninstall via product code found in registry UninstallString before touching files
    foreach ($r in $regPaths) {
        try {
            if (Test-Path $r) {
                $props = Get-ItemProperty -Path $r -ErrorAction Stop
                if (Get-Member -InputObject $props -Name 'UninstallString' -MemberType Properties -ErrorAction SilentlyContinue) {
                    $uninstallString = $props.UninstallString
                    if ($uninstallString -match '\{[0-9A-Fa-f\-]{36}\}') {
                        $productCode = $matches[0]
                        Write-RemediationLog ([string]::Format("Found product code in registry {0}: {1}", $r, $productCode))
                        if ($isDryRun) {
                            Write-RemediationLog ([string]::Format("DryRun: would run msiexec /x {0} /quiet /norestart", $productCode))
                        } else {
                            try {
                                Write-RemediationLog ([string]::Format("Running msiexec to uninstall product code: {0}", $productCode))
                                $proc = Start-Process -FilePath msiexec.exe -ArgumentList "/x $productCode /quiet /norestart" -Wait -PassThru -NoNewWindow
                                if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
                                    Write-RemediationLog ([string]::Format("msiexec reported success (exit {0}) for product {1}", $proc.ExitCode, $productCode))
                                    $didWork = $true
                                } else {
                                    Write-RemediationLog ([string]::Format("msiexec returned exit code {0} for product {1}", $proc.ExitCode, $productCode))
                                }
                            } catch {
                                $err = $_.Exception.Message
                                Write-RemediationLog ([string]::Format("Failed to run msiexec for product {0}: {1}", $productCode, $err))
                            }
                        }
                    } else {
                        Write-RemediationLog ([string]::Format("No product code GUID found in UninstallString for registry key {0}", $r))
                    }
                } else {
                    Write-RemediationLog ([string]::Format("Registry key {0} has no UninstallString property", $r))
                }
            } else {
                Write-RemediationLog ([string]::Format("Registry key not present: {0}", $r))
            }
        } catch {
            $err = $_.Exception.Message
            Write-RemediationLog ([string]::Format("Error processing registry key {0}: {1}", $r, $err))
        }
    }

    # Find pwsh.exe under the folder (if any)
    $pwsh = Get-ChildItem -Path $targetFolder -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -ieq 'pwsh.exe' } |
            Select-Object -First 1

    if ($pwsh) {
        Write-RemediationLog "Found pwsh.exe at: $($pwsh.FullName)"

        # Find processes using that exact executable via WMI/CIM
        $procs = Get-CimInstance -ClassName Win32_Process -Filter "ExecutablePath = '$($pwsh.FullName -replace "'", "''")'" -ErrorAction SilentlyContinue

        if ($procs) {
            foreach ($p in $procs) {
                Write-RemediationLog "Found running process using pwsh.exe (PID=$($p.ProcessId))."
                if (-not $isDryRun) {
                    try {
                        Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop
                        Write-RemediationLog "Stopped process PID=$($p.ProcessId)"
                    } catch {
                        $err = $_.Exception.Message
                        Write-RemediationLog ([string]::Format("Failed to stop PID={0}: {1}", $p.ProcessId, $err))
                    }
                } else {
                    Write-RemediationLog "DryRun: would stop process PID=$($p.ProcessId)"
                }
            }
        } else {
            Write-RemediationLog "No running processes found that reference this pwsh.exe"
        }

        # Attempt to remove executable
                if ($isDryRun) {
            Write-RemediationLog "DryRun: would remove file: $($pwsh.FullName)"
        } else {
            try {
                # Ensure file is not read-only and remove
                if (Test-Path $pwsh.FullName) {
                    # Try to remove; on permission issues attempt takeown/icacls
                    try {
                        Remove-Item -Path $pwsh.FullName -Force -ErrorAction Stop
                        Write-RemediationLog "Removed file: $($pwsh.FullName)"
                        $didWork = $true
                    } catch {
                        $err = $_.Exception.Message
                        Write-RemediationLog ([string]::Format("Remove-Item failed, attempting takeown/icacls: {0}", $err))
                        # Attempt to take ownership and grant full control
                        try {
                            & takeown.exe /F "$($pwsh.FullName)" /A | Out-Null
                            & icacls.exe "$($pwsh.FullName)" /grant Administrators:F /C | Out-Null
                            Remove-Item -Path $pwsh.FullName -Force -ErrorAction Stop
                            Write-RemediationLog ([string]::Format("Removed file after takeown/icacls: {0}", $pwsh.FullName))
                            $didWork = $true
                        } catch {
                            $err2 = $_.Exception.Message
                            Write-RemediationLog ([string]::Format("Failed to remove file after takeown/icacls: {0}", $err2))
                        }
                    }
                }
            } catch {
                $err = $_.Exception.Message
                Write-RemediationLog ([string]::Format("Unexpected error removing file: {0}", $err))
            }
        }
    } else {
        Write-RemediationLog "No pwsh.exe detected under $targetFolder"
    }

    # Remove package cache folder
    if ($isDryRun) {
        Write-RemediationLog "DryRun: would remove folder: $targetFolder"
    } else {
        try {
            if (Test-Path $targetFolder) {
                Remove-Item -Path $targetFolder -Recurse -Force -ErrorAction Stop
                Write-RemediationLog "Removed folder: $targetFolder"
                $didWork = $true
            }
        } catch {
            $err = $_.Exception.Message
            Write-RemediationLog ([string]::Format("Failed to remove folder {0}: {1}", $targetFolder, $err))
        }
    }

    # Remove Uninstall registry entries for the GUID in both 64-bit and 32-bit views
    $regPaths = @(
        "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\$guid",
        "HKLM:\\SOFTWARE\\Wow6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\$guid"
    )

    foreach ($r in $regPaths) {
        if (Test-Path $r) {
            if ($isDryRun) {
                Write-RemediationLog "DryRun: would remove registry key: $r"
            } else {
                try {
                    Remove-Item -Path $r -Recurse -Force -ErrorAction Stop
                    Write-RemediationLog "Removed registry key: $r"
                    $didWork = $true
                } catch {
                    $err = $_.Exception.Message
                    Write-RemediationLog ([string]::Format("Failed to remove registry key {0}: {1}", $r, $err))
                }
            }
        } else {
            Write-RemediationLog "Registry key not present: $r"
        }
    }

    if ($didWork) {
        Write-RemediationLog "Remediation completed. (DryRun=$isDryRun)"
        exit 0
    } else {
        Write-RemediationLog "Nothing removed. (DryRun=$isDryRun)"
        exit 0
    }

} catch {
    $err = $_.Exception.Message
    Write-RemediationLog ([string]::Format("Fatal error during remediation: {0}", $err))
    exit 1
}
