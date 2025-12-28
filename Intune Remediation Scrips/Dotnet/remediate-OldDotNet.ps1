<#
.SYNOPSIS
    Removes old .NET Framework and .NET Core installations
.DESCRIPTION
    Uninstalls outdated versions of .NET Framework and .NET Core/5/6/7
#>

try {
    # Function to uninstall program using WMI
    function Uninstall-Program {
        param (
            [string]$ProgramName
        )
        
        $uninstallKeys = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )

        foreach ($key in $uninstallKeys) {
            Get-ItemProperty $key | 
            Where-Object { $_.DisplayName -like "*$ProgramName*" } |
            ForEach-Object {
                if ($_.UninstallString) {
                    $uninstallString = $_.UninstallString
                    
                    # Handle MSI uninstalls
                    if ($uninstallString -match "^MsiExec.exe") {
                        $guid = $uninstallString -replace ".*({[0-9A-F-]+}).*", '$1'
                        Write-Host "Uninstalling $($_.DisplayName) using MSI..."
                        Start-Process "msiexec.exe" -ArgumentList "/x $guid /quiet /norestart" -Wait
                    }
                    # Handle executable uninstalls
                    else {
                        Write-Host "Uninstalling $($_.DisplayName) using uninstall string..."
                        $uninstallString = $uninstallString -replace "^`"", "" -replace "`"$", ""
                        Start-Process $uninstallString -ArgumentList "/silent" -Wait
                    }
                }
            }
        }
    }

    # Remove old .NET Core runtimes
    $dotnetCommand = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($dotnetCommand) {
        $installedVersions = & dotnet --list-runtimes
        
        # Define version thresholds (update these as needed)
        $minVersions = @{
            'Microsoft.NETCore.App' = '8.0'
            'Microsoft.AspNetCore.App' = '8.0'
            'Microsoft.WindowsDesktop.App' = '8.0'
        }

        foreach ($version in $installedVersions) {
            if ($version -match '(.+?)\s(\d+\.\d+\.\d+)') {
                $runtime = $matches[1]
                $ver = $matches[2]
                
                # Check if this runtime should be removed
                foreach ($minVer in $minVersions.GetEnumerator()) {
                    if ($runtime -like "*$($minVer.Key)*") {
                        if ([version]$ver -lt [version]$minVer.Value) {
                            Write-Host "Removing $runtime $ver..."
                            & dotnet --uninstall-runtime $ver --runtime $runtime
                        }
                    }
                }
            }
        }
    }

    # Remove old .NET Framework versions (if needed)
    # Note: Removing .NET Framework versions is not recommended as it might break dependencies
    # Instead, ensure the latest version is installed

    # Clean up installation files
    $paths = @(
        "$env:SystemDrive\ProgramData\Package Cache",
        "$env:LocalAppData\Microsoft\dotnet",
        "$env:ProgramData\Microsoft\dotnet"
    )

    foreach ($path in $paths) {
        if (Test-Path $path) {
            Get-ChildItem -Path $path -Directory |
            Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
            ForEach-Object {
                try {
                    Remove-Item $_.FullName -Recurse -Force
                    Write-Host "Cleaned up $($_.FullName)"
                } catch {
                    Write-Warning "Could not remove $($_.FullName): $_"
                }
            }
        }
    }

    Write-Host "Cleanup completed successfully"
    Exit 0

} catch {
    Write-Error "Error during .NET cleanup: $_"
    Exit 1
}