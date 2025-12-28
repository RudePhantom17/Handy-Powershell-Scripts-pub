<#
Version: 1.0
Author: 
- Joey Verlinden (joeyverlinden.com)
- Andrew Taylor (andrewstaylor.com)
- Florian Slazmann (scloud.work)
- Jannik Reinhard (jannikreinhard.com)
- Adam Gell
Script: detect.ps1
Description: uninstalls if app exists, only checks/uninstalls per-user Chrome in HKCU
Hint: This is a community script. There is no guarantee for this. Please check thoroughly before running.
Version 1.0: Init
Run as: User
Context: 64 Bit
#> 


# Detection
$defaultSpotifyPath = "C:\Users\*\AppData\Roaming\Spotify\Spotify.exe"

# Define custom installation paths
    $customPaths = @(
        "$env:ProgramFiles\Spotify",
        "$env:ProgramFiles(x86)\Spotify",
        "$env:LOCALAPPDATA\Spotify"
    # Add more paths as needed
)

# Check if Spotify is installed in default path
$SpotifyInstalled = Test-Path $defaultSpotifyPath

# Check if Spotify is installed in any custom paths
foreach ($customPath in $customPaths) {
    if (Test-Path $customPath) {
        $SpotifyInstalled = $true
        break
    }
}

if (!$SpotifyInstalled) {
    Write-Host "Spotify is not installed."
    exit 0
} else {
    Write-Host "Spotify is installed."
    exit 1
}