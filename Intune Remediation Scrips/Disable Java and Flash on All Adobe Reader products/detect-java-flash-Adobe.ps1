<# 
.INFORMATION 
   Description: Detection Script: Checks if JavaScript and Flash are disabled on all Adobe Reader/Acrobat products
   Author:	Kane Walsh
   Version:	1.0
   Date:	23/06/2025 
   Requires:	to be run as an Intune remediation script
.VERSION
  23/06/2025	1.0		First Version
#> 

# Check for registry keys for different Adobe products and versions (32-bit and 64-bit)
$adobereader = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
$adobedc = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
$adobe11 = Test-Path -Path 'HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown'
$adobereader64 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown'
$adobedc64 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'
$adobe1164 = Test-Path -Path 'HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown'

# Check registry values for Acrobat Reader DC (32-bit)
If($adobereader){
    # Get Flash and JavaScript settings
    $adobereaderflash = (Get-ItemProperty -Path "HKLM:SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown").bEnableFlash
    $adobereaderjs = (Get-ItemProperty -Path "HKLM:SOFTWARE\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown").bDisableJavaScript

    # Compliant if Flash is disabled (0) and JavaScript is disabled (1)
    If(($adobereaderflash -eq 0) -and ($adobereaderjs -eq 1)){
        $ResultReader = "True"
    }
    Else {$ResultReader = "False"}
}

# Check registry values for Adobe Acrobat DC (32-bit)
If($adobedc){
    # Get JavaScript setting
    $adobedcjs = (Get-ItemProperty -Path "HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown").bDisableJavaScript
    # Compliant if JavaScript is disabled (1)
    If($adobedcjs -eq 1){
        $ResultAcrobat = "True"
    }
    Else {$ResultAcrobat = "False"}
}

# Check registry values for Adobe Acrobat 11 (32-bit)
If($adobe11){
    # Get JavaScript and Flash settings
    $adobe11js = (Get-ItemProperty -Path "HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown").bDisableJavaScript
    $adobe11flash = (Get-ItemProperty -Path "HKLM:SOFTWARE\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown").bEnableFlash
    # Compliant if Flash is enabled (1) and JavaScript is disabled (1)
    If(($adobe11flash -eq 1) -and ($adobe11js -eq 1)){
        $ResultAcrobat11 = "True"
    }
    Else {$ResultAcrobat11 = "False"}
}

# Check registry values for Acrobat Reader DC (64-bit)
If($adobereader64){
    # Get Flash and JavaScript settings
    $adobereaderflash64 = (Get-ItemProperty -Path "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown").bEnableFlash
    $adobereaderjs64 = (Get-ItemProperty -Path "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Acrobat Reader\DC\FeatureLockDown").bDisableJavaScript

    # Compliant if Flash is disabled (0) and JavaScript is disabled (1)
    If(($adobereaderflash64 -eq 0) -and ($adobereaderjs64 -eq 1)){
        $ResultReader64 = "True"
    }
    Else {$ResultReader64 = "False"}
}

# Check registry values for Adobe Acrobat DC (64-bit)
If($adobedc64){
    # Get JavaScript setting
    $adobedcjs64 = (Get-ItemProperty -Path "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown").bDisableJavaScript
    # Compliant if JavaScript is disabled (1)
    If($adobedcjs64 -eq 1){
        $ResultAcrobat64 = "True"
    }
    Else {$ResultAcrobat64 = "False"}
}

# Check registry values for Adobe Acrobat 11 (64-bit)
If($adobe1164){
    # Get JavaScript and Flash settings
    $adobe11js64 = (Get-ItemProperty -Path "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown").bDisableJavaScript
    $adobe11flash64 = (Get-ItemProperty -Path "HKLM:SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\11.0\FeatureLockDown").bEnableFlash
    # Compliant if Flash is enabled (1) and JavaScript is disabled (1)
    If(($adobe11flash64 -eq 1) -and ($adobe11js64 -eq 1)){
        $ResultAcrobat1164 = "True"
    }
    Else {$ResultAcrobat1164 = "False"}
}

# Check results and give proper exit code
# If any product is not compliant, exit 1 (error). Skip products not found.

$results = @{}
if ($ResultAcrobat)      { $results["Acrobat_DC_32"]      = $ResultAcrobat }
if ($ResultReader)       { $results["Reader_DC_32"]       = $ResultReader }
if ($ResultAcrobat11)    { $results["Acrobat_11_32"]      = $ResultAcrobat11 }
if ($ResultAcrobat64)    { $results["Acrobat_DC_64"]      = $ResultAcrobat64 }
if ($ResultReader64)     { $results["Reader_DC_64"]       = $ResultReader64 }
if ($ResultAcrobat1164)  { $results["Acrobat_11_64"]      = $ResultAcrobat1164 }

$failed = $results.GetEnumerator() | Where-Object { $_.Value -eq "False" }

if ($failed.Count -gt 0) {
    Write-Host "Registry Remediations not found for the following products:"
    foreach ($item in $failed) {
        Write-Host " - $($item.Key)"
    }
    Exit 1
} elseif ($results.Count -eq 0) {
    Write-Host "No Adobe products detected or missing registry keys!"
    Exit 0
} else {
    Write-Host "All detected Adobe products are compliant."
    Exit 0
}