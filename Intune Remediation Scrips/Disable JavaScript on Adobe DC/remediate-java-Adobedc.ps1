# Remediation Script: Disables JavaScript in Adobe Acrobat DC via registry

$RegPath = "HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
$RegName = "bDisableJavaScript"
$RegValue = 1

# Ensure the registry path exists
If (-not (Test-Path $RegPath)) {
    New-Item -Path $RegPath -Force | Out-Null
}

# Set the registry value to disable JavaScript
New-ItemProperty -Path $RegPath -Name $RegName -Value $RegValue -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null

Write-Output "JavaScript has been disabled in Adobe Acrobat DC."