<#
.SYNOPSIS
	Detection script for PowerShell package cache GUID entry.

.DESCRIPTION
	Checks for the presence of the package cache folder at:
	C:\ProgramData\Package Cache\{1285c164-e6ee-4760-9700-53b6d5151739}

	If found, the script will attempt to locate a PowerShell binary (pwsh.exe)
	under that folder and emit a compact JSON object with detection details.

	This script is suitable for use as an Intune Proactive Remediation detection
	script: it emits output only when remediation is required (folder present).

.OUTPUTS
	JSON when found (example):
	  { "Found": true, "Path": "<path>", "Pwsh": "<exe path>", "Version": "<file version>" }

	No output when not found (Intune treats empty output as no remediation needed).

.NOTES
	Exit code: 0
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Intune-friendly detection script
# - Writes a compact JSON object to stdout only when remediation is required (Found = true)
# - Logs a small trace file under ProgramData for troubleshooting when running as SYSTEM

$logDir = Join-Path $env:ProgramData 'IntuneRemediation\DetectPowerShell'
if (-not (Test-Path $logDir)) { New-Item -Path $logDir -ItemType Directory -Force | Out-Null }
$logFile = Join-Path $logDir "Detect-powershell-$(Get-Date -Format yyyyMMdd_HHmmss).log"

function Write-DetectLog { param($m) $l = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"; Add-Content -Path $logFile -Value $l -ErrorAction SilentlyContinue; Write-Output $l }

try {
	$packagePath = 'C:\ProgramData\Package Cache\{1285c164-e6ee-4760-9700-53b6d5151739}'
	Write-DetectLog "Checking package path: $packagePath"

	$found = $false
	$foundPath = $null
	$foundBinary = $null
	$foundVersion = $null
	$registryMatch = $false
	$productCode = $null

	# Quick check: package folder exists?
	if (Test-Path -Path $packagePath) {
		Write-DetectLog "Package folder exists"
		$found = $true
		$foundPath = $packagePath

		# Look for installer exe or pwsh binary inside the package folder
		$candidates = @('pwsh.exe', 'PowerShell-7.5.3-win-x64.exe', 'PowerShell-7.5.2-win-x64.exe')
		foreach ($name in $candidates) {
			$file = Get-ChildItem -Path $packagePath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ieq $name } | Select-Object -First 1
			if ($file) {
				$foundBinary = $file.FullName
				try { $foundVersion = (Get-Item $file.FullName).VersionInfo.FileVersion } catch { $foundVersion = $null }
				break
			}
		}
	}

	# Also check Uninstall registry keys for this GUID (both hives)
	$regPaths = @(
		'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{1285c164-e6ee-4760-9700-53b6d5151739}',
		'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{1285c164-e6ee-4760-9700-53b6d5151739}'
	)
	foreach ($r in $regPaths) {
		try {
			if (Test-Path $r) {
				$props = Get-ItemProperty -Path $r -ErrorAction Stop
				$registryMatch = $true
				$found = $true
				$productCode = $props.PSChildName
				Write-DetectLog "Found uninstall registry key: $r"
				if ($props.PSObject.Properties.Name -contains 'DisplayVersion') { Write-DetectLog "DisplayVersion: $($props.DisplayVersion)" }
				if ($props.PSObject.Properties.Name -contains 'DisplayName') { Write-DetectLog "DisplayName: $($props.DisplayName)" }
			}
		} catch {
			$err = $_.Exception.Message
			Write-DetectLog ([string]::Format("Error reading registry key {0}: {1}", $r, $err))
		}
	}

	if ($found) {
		$out = [pscustomobject]@{
			Found = $true
			Path = $foundPath
			Binary = $foundBinary
			Version = $foundVersion
			Registry = $registryMatch
			ProductCode = $productCode
		}
		# Emit compact JSON so Intune sees non-empty output and runs remediation
		$out | ConvertTo-Json -Compress
		# Non-empty output indicates remediation is required for Intune; return exit code 1
		exit 1
	}

	# No findings -> exit 0 (compliant)
	exit 0

} catch {
	Write-DetectLog "Detection error: $($_.Exception.Message)"
	# Do not fail detection script. Emit a safe JSON indicating not found to avoid false positives.
	$obj = @{ Found = $false; Error = $_.Exception.Message }
	$obj | ConvertTo-Json -Compress
	exit 0
}
