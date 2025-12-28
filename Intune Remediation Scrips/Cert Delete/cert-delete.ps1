param (
    [Parameter(Mandatory = $false)]
    [string]$CAName = "",
    $deviceName = $env:COMPUTERNAME,
    [Parameter(Mandatory = $false)]
    [string]$localname = $deviceName
)

# Output the device name
Write-Host "Device Name: $deviceName" -ForegroundColor Yellow

# Initialize log content
$log = @()
$log += "Device Name: $deviceName"

try {
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store("My","LocalMachine")
    $store.Open("ReadWrite")

    if ($CAName) {
        $issuedCerts = $store.Certificates | Where-Object { $_.Issuer -like "*$CAName*" }
        if ($issuedCerts.Count -gt 0) {
            Write-Host "Certificates issued by CA '$CAName':" -ForegroundColor Cyan
            $log += "Certificates issued by CA '$CAName':"
            foreach ($cert in $issuedCerts) {
                Write-Host "Deleting certificate: Subject: $($cert.Subject) | Thumbprint: $($cert.Thumbprint)" -ForegroundColor Yellow
                $log += "Deleting certificate: Subject: $($cert.Subject) | Thumbprint: $($cert.Thumbprint)"
                $store.Remove($cert)
            }
            Write-Host "All certificates issued by '$CAName' have been deleted." -ForegroundColor Green
            $log += "All certificates issued by '$CAName' have been deleted."
        } else {
            Write-Host "No certificates found issued by CA '$CAName'."
            $log += "No certificates found issued by CA '$CAName'."
        }
    }

    $store.Close()
} catch {
    Write-Error "An error occurred: $_"
    $log += "An error occurred: $_"
}

# Trigger Intune sync and log the result
try {
    Write-Host "Triggering Intune sync..." -ForegroundColor Yellow
    $syncResult = Start-Process -FilePath "powershell.exe" -ArgumentList "-Command", "Invoke-Expression 'dsregcmd /sync'" -WindowStyle Hidden -Wait -PassThru
    if ($syncResult.ExitCode -eq 0) {
        $log += "Intune sync triggered successfully."
        Write-Host "Intune sync triggered successfully." -ForegroundColor Green
    } else {
        $log += "Intune sync failed with exit code $($syncResult.ExitCode)."
        Write-Host "Intune sync failed with exit code $($syncResult.ExitCode)." -ForegroundColor Red
    }
} catch {
    $log += "Failed to trigger Intune sync: $_"
    Write-Error "Failed to trigger Intune sync: $_"
}

# Write log to file
$logPath = "$env:ProgramData\cert-delete-log.txt"
$log | Out-File -FilePath $logPath -Encoding UTF8 -Append
Write-Host "Log written to $logPath" -ForegroundColor Green