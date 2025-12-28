<# 
.INFORMATION 
   Description: Fix unquoted service paths - Intune Remediation Version
   Author: Kane Walsh
   Version: 2.0
   Date: 17/09/2025
   Requires: NA 
.VERSION
  17/09/2025    2.0     Intune Remediation Version
  09/09/2025    1.0     First Version
#> 

# Initialize logging
$LogPath = "$env:ProgramData\Microsoft\IntuneManagementExtension\Logs"
$LogFile = "$LogPath\UnquotedServicePaths.log"

# Function to write to log file
function Write-Log {
    param($Message)
    $LogMessage = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'): $Message"
    $LogMessage | Out-File -FilePath $LogFile -Append
    Write-Host $Message
}

# Function to fix service paths
function Fix-ServicePath {
    try {
        $modified = $false
        
        # Fix Services
        $services = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\" -ErrorAction SilentlyContinue
        foreach ($service in $services) {
            try {
                $imagePath = (Get-ItemProperty $service.PSPath).ImagePath
                if ($imagePath) {
                    # Check if path needs quotes
                    if (($imagePath -like "* *") -and ($imagePath -notLike '"*"*') -and ($imagePath -like '*.exe*')) {
                        $newPath = ($imagePath -split ".exe ")[0]
                        $key = ($imagePath -split ".exe ")[1]
                        
                        if ($newPath -like "* *") {
                            # Create backup
                            $backupPath = "$LogPath\Backups"
                            if (!(Test-Path $backupPath)) {
                                New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
                            }
                            $backupFile = "$backupPath\Service_$($service.PSChildName)_$(Get-Date -Format 'yyyyMMdd_HHmmss').reg"
                            $regPath = $service.PSPath -replace 'Microsoft\.PowerShell\.Core\\Registry\:\:HKEY_LOCAL_MACHINE\\', ''
                            reg export "HKLM\$regPath" $backupFile /y | Out-Null
                            
                            # Fix the path
                            $newValue = "`"$newPath.exe`""
                            if ($key) { $newValue += " $key" }
                            
                            Write-Log "Fixing service path: $($service.PSChildName)"
                            Write-Log "Old path: $imagePath"
                            Write-Log "New path: $newValue"
                            
                            Set-ItemProperty -Path $service.PSPath -Name "ImagePath" -Value $newValue
                            $modified = $true
                        }
                    }
                }
            }
            catch {
                Write-Log "Error processing service $($service.PSChildName): $_"
            }
        }

        # Fix Uninstall Strings
        $uninstallPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )

        foreach ($path in $uninstallPaths) {
            Get-ItemProperty $path | ForEach-Object {
                if ($_.UninstallString -and ($_.UninstallString -like "* *") -and ($_.UninstallString -notLike '"*"*')) {
                    try {
                        $newUninstall = "`"$($_.UninstallString)`""
                        Write-Log "Fixing uninstall string for $($_.DisplayName)"
                        Write-Log "Old string: $($_.UninstallString)"
                        Write-Log "New string: $newUninstall"
                        
                        Set-ItemProperty -Path $_.PSPath -Name "UninstallString" -Value $newUninstall
                        $modified = $true
                    }
                    catch {
                        Write-Log "Error fixing uninstall string for $($_.DisplayName): $_"
                    }
                }
            }
        }

        # Return results
        if ($modified) {
            Write-Log "Completed - Found and fixed unquoted paths"
            Exit 0
        } else {
            Write-Log "Completed - No unquoted paths found"
            Exit 0
        }
    }
    catch {
        Write-Log "Critical error: $_"
        Exit 1
    }
}

# Main execution
try {
    Write-Log "Starting unquoted service path remediation on $env:COMPUTERNAME"
    Fix-ServicePath
}
catch {
    Write-Log "Script failed: $_"
    Exit 1
}