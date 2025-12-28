# Detection Script: Checks if JavaScript is disabled in Adobe Acrobat DC

$RegPath = "HKLM:\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown"
$RegName = "bDisableJavaScript"
$ExpectedValue = 1

Try {
    # Get the registry value
    $CurrentValue = Get-ItemProperty -Path $RegPath -Name $RegName -ErrorAction Stop | Select-Object -ExpandProperty $RegName
    If ($CurrentValue -eq $ExpectedValue) {
        Write-Output "Compliant"
        Exit 0
    } else {
        Write-Warning "Not Compliant"
        Exit 1
    }
}
Catch {
    # Registry value not found or error occurred
    Write-Warning "Not Compliant"
    Exit 1
}