<#
.SYNOPSIS
    Detects old .NET Framework and .NET Core installations
.DESCRIPTION
    Checks for outdated versions of .NET Framework and .NET Core/5/6/7
    Exit Code 0: No old versions found (compliant)
    Exit Code 1: Old versions found (non-compliant)
#>

try {
    # Initialize arrays for old versions
    $oldVersionsFound = @()

    # Check .NET Framework versions
    $frameworkPath = "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full"
    if (Test-Path $frameworkPath) {
        $release = (Get-ItemProperty $frameworkPath).Release
        # Check if .NET Framework is below 4.8 (528040)
        if ($release -lt 528040) {
            $oldVersionsFound += ".NET Framework $((Get-ItemProperty $frameworkPath).Version)"
        }
    }

    # Check installed .NET Core/5/6/7 versions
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
                
                # Check if this runtime has a minimum version requirement
                foreach ($minVer in $minVersions.GetEnumerator()) {
                    if ($runtime -like "*$($minVer.Key)*") {
                        if ([version]$ver -lt [version]$minVer.Value) {
                            $oldVersionsFound += "$runtime $ver"
                        }
                    }
                }
            }
        }
    }

    # Check for results
    if ($oldVersionsFound.Count -gt 0) {
        Write-Host "Found outdated .NET versions:"
        $oldVersionsFound | ForEach-Object { Write-Host " - $_" }
        Exit 1
    } else {
        Write-Host "No outdated .NET versions found."
        Exit 0
    }

} catch {
    Write-Error "Error during .NET version detection: $_"
    Exit 1
}