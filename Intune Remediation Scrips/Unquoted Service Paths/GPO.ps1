<# 
.INFORMATION 
   Description: Fix unquoted service paths - GPO Version
   Author: Kane Walsh
   Version: 1.1
   Date: 15/09/2025
   Requires: NA 
.VERSION
  15/09/2025    1.1     GPO Compatible Version
  09/09/2025    1.0     First Version
#> 

# Set up logging
$LogPath = "$env:SystemRoot\Logs\ServicePaths"
$LogFile = "$LogPath\UnquotedServicePaths.log"

# Create log directory if it doesn't exist
if (-not (Test-Path $LogPath)) {
    try {
        New-Item -ItemType Directory -Path $LogPath -Force | Out-Null
    } catch {
        Write-EventLog -LogName 'Application' -Source 'UnquotedServicePaths' -EventId 1001 -EntryType Error -Message "Failed to create log directory: $_"
        exit 1
    }
}

# Function to write to both log file and event log
function Write-LogEntry {
    param(
        [string]$Message,
        [string]$Type = 'Information'
    )
    
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$Timestamp : $Message" | Out-File -FilePath $LogFile -Append
    
    # Determine EventID based on message type
    $EventID = switch ($Type) {
        'Error'   { 1001 }
        'Warning' { 1002 }
        default   { 1000 }
    }
    
    # Create event source if it doesn't exist
    if (-not [System.Diagnostics.EventLog]::SourceExists('UnquotedServicePaths')) {
        try {
            New-EventLog -LogName 'Application' -Source 'UnquotedServicePaths'
        } catch {
            # If we can't create the event source, just write to the log file
            return
        }
    }
    
    Write-EventLog -LogName 'Application' -Source 'UnquotedServicePaths' -EventId $EventID -EntryType $Type -Message $Message
}

# Function to fix service paths
function Fix-ServicePath {
    param(
        [bool]$FixServices = $true,
        [bool]$FixUninstall = $true,
        [bool]$CreateBackup = $true
    )

    Write-LogEntry "Starting service path remediation"

    # Backup location
    $BackupPath = "$env:SystemRoot\Logs\ServicePaths\Backup"
    if ($CreateBackup -and -not (Test-Path $BackupPath)) {
        New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null
    }

    # Get all services
    $serviceKeys = Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\' -ErrorAction SilentlyContinue
    
    foreach ($service in $serviceKeys) {
        try {
            $imagePath = (Get-ItemProperty "$($service.PSPath)")
            if ($imagePath.ImagePath) {
                $path = $imagePath.ImagePath
                
                # Check if path needs quotes
                if (($path -like "* *") -and ($path -notLike '"*"*') -and ($path -like '*.exe*')) {
                    # Backup before changing
                    if ($CreateBackup) {
                        $backupFile = Join-Path $BackupPath "Service_$($service.PSChildName)_$(Get-Date -Format 'yyyyMMdd_HHmmss').reg"
                        Write-LogEntry "Creating backup for $($service.PSChildName) at $backupFile"
                        $regPath = $service.PSPath -replace 'Microsoft\.PowerShell\.Core\\Registry\:\:HKEY_LOCAL_MACHINE\\', ''
                        reg export "HKLM\$regPath" $backupFile | Out-Null
                    }

                    # Fix the path
                    $newPath = $path -replace '^([^"]\S*?\s+.*?\.exe)(.*)$', '"`$1"`$2'
                    Set-ItemProperty -Path $service.PSPath -Name "ImagePath" -Value $newPath
                    Write-LogEntry "Fixed path for service $($service.PSChildName)" -Type 'Information'
                }
            }
        } catch {
            Write-LogEntry "Error processing service $($service.PSChildName): $_" -Type 'Error'
        }
    }

    # Fix uninstall strings if enabled
    if ($FixUninstall) {
        $uninstallPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )

        foreach ($path in $uninstallPaths) {
            Get-ItemProperty $path | ForEach-Object {
                if ($_.UninstallString -and ($_.UninstallString -like "* *") -and ($_.UninstallString -notLike '"*"*')) {
                    try {
                        $newUninstall = $_.UninstallString -replace '^([^"]\S*?\s+.*?\.exe)(.*)$', '"`$1"`$2'
                        Set-ItemProperty -Path $_.PSPath -Name "UninstallString" -Value $newUninstall
                        Write-LogEntry "Fixed uninstall string for $($_.DisplayName)" -Type 'Information'
                    } catch {
                        Write-LogEntry "Error fixing uninstall string for $($_.DisplayName): $_" -Type 'Error'
                    }
                }
            }
        }
    }

    Write-LogEntry "Service path remediation completed"
}

# Main execution
try {
    Write-LogEntry "Script started on computer: $env:COMPUTERNAME"
    Fix-ServicePath -FixServices $true -FixUninstall $true -CreateBackup $true
    Write-LogEntry "Script completed successfully"
    exit 0
} catch {
    Write-LogEntry "Script failed with error: $_" -Type 'Error'
    exit 1
}