<# 
.INFORMATION 
   Description: Remediation Script: Disables JavaScript and Flash for all Adobe Reader/Acrobat products (32/64-bit)
   Author:	Kane Walsh
   Version:	1.0
   Date:	23/06/2025 
   Requires:	to be run as an Intune remediation script
.VERSION
  23/06/2025	1.0		First Version
#> 

# Check for registry keys for Adobe Reader and Acrobat (various versions and architectures)
$adobereader = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
$adobedc = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
$adobe11 = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown'
$adobereader64 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
$adobedc64 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
$adobe1164 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown'


# Helper function to ensure registry path exists
function Ensure-RegistryPath {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

# If keys exist, ensure path exists and add/update reg values

# Acrobat Reader DC (32-bit)
if ($adobereader) {
    $path = "HKLM:SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable Flash and JavaScript
    New-ItemProperty $path -Name "bEnableFlash" -Value 0 -PropertyType DWORD -Force
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}

# Adobe Acrobat 11 (32-bit)
if ($adobe11) {
    $path = "HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable Flash and JavaScript
    New-ItemProperty $path -Name "bEnableFlash" -Value 0 -PropertyType DWORD -Force
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}

# Adobe Acrobat DC (32-bit)
if ($adobedc) {
    $path = "HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable JavaScript
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}

# Acrobat Reader DC (64-bit)
if ($adobereader64) {
    $path = "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable Flash and JavaScript
    New-ItemProperty $path -Name "bEnableFlash" -Value 0 -PropertyType DWORD -Force
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}

# Adobe Acrobat 11 (64-bit)
if ($adobe1164) {
    $path = "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable Flash and JavaScript
    New-ItemProperty $path -Name "bEnableFlash" -Value 0 -PropertyType DWORD -Force
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}

# Adobe Acrobat DC (64-bit)
if ($adobedc64) {
    $path = "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
    Ensure-RegistryPath $path
    # Disable JavaScript
    New-ItemProperty $path -Name "bDisableJavaScript" -Value 1 -PropertyType DWORD -Force
}
# Logging function
function Write-Log {
    param (
        [string]$Message
    )
    $logPath = "$env:ProgramData\Microsoft\IntuneManagementExtension\Logs\AdobeRemediation.log"
    $logDir = Split-Path $logPath
    if (-not (Test-Path $logDir)) {
        New-Item -Path $logDir -ItemType Directory -Force | Out-Null
    }
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $logPath -Value "$timestamp - $Message"
}

# Log changes for each registry modification
if ($adobereader) {
    Write-Log "Set bEnableFlash=0 and bDisableJavaScript=1 at HKLM:\SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown"
}
if ($adobe11) {
    Write-Log "Set bEnableFlash=0 and bDisableJavaScript=1 at HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown"
}
if ($adobedc) {
    Write-Log "Set bDisableJavaScript=1 at HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
}
if ($adobereader64) {
    Write-Log "Set bEnableFlash=0 and bDisableJavaScript=1 at HKLM:\SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown"
}
if ($adobe1164) {
    Write-Log "Set bEnableFlash=0 and bDisableJavaScript=1 at HKLM:\SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown"
}
if ($adobedc64) {
    Write-Log "Set bDisableJavaScript=1 at HKLM:\SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
}