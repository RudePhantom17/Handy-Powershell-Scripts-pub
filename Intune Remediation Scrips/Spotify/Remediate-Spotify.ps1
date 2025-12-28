<#
Version: 1.0
Author: 
https://www.itninja.com/question/uninstalling-spotify - SVG AG
Script: remediate-Spotify.ps1
Description: Removes Spotify
Hint: This is a community script. There is no guarantee for this. Please check thoroughly before running.
Version 1.0: Init
Run as: System
Context: 64 Bit
#> 

#TransScript

$path = "c:\temp"

If(!(test-path -PathType container $path))
{
      New-Item -ItemType Directory -Path $path
}

Start-Transcript -Path "$path\$(get-date -f yyyy-MM-dd)-Spotify-transcript.log" -Append

# set working directory
#$CurrentLocation = Split-Path -Parent $MyInvocation.MyCommand.Path;

# end running processes
$RunningApp = Get-Process -Name "spotify*"
If ($RunningApp) {
    Stop-Process -InputObject $RunningApp -Force
}

# Define custom installation paths using environment variables
$customPaths = @(
    "$env:ProgramFiles\Spotify",
    "$env:ProgramFiles(x86)\Spotify",
    "$env:LOCALAPPDATA\Spotify"
    # Add more paths as needed
)

# Check default and custom paths for Spotify
$UserFolders = Get-ChildItem -Directory "c:\users"
ForEach ($Folder in $UserFolders) {
    $WorkingDir = "C:\\Users\\" + "$Folder"
    $defaultPath = "$WorkingDir\appdata\roaming\spotify"

    # Check default path
    If (Test-Path $defaultPath) {
        Write-Host "Spotify found in default path: $defaultPath"
        Start-Process -FilePath $defaultPath\spotify.exe -ArgumentList "/uninstall /silent"
        Start-Sleep -s 10
        Remove-Item $defaultPath -Force -Recurse
        Remove-Item $WorkingDir\appdata\local\spotify -Force -Recurse
        Remove-Item $WorkingDir\desktop\spotify.lnk -Force -Recurse
    }

    # Check custom paths
    ForEach ($customPath in $customPaths) {
        If (Test-Path $customPath) {
            Write-Host "Spotify found in custom path: $customPath"
            Start-Process -FilePath $customPath\spotify.exe -ArgumentList "/uninstall /silent"
            Start-Sleep -s 10
            Remove-Item $customPath -Force -Recurse
        }
    }
}

# remove leftover listing in programs and features
$UserKey = Get-ChildItem -Path Microsoft.PowerShell.Core\Registry::HKEY_USERS

ForEach ($Key in $UserKey) {
    If (Test-Path Microsoft.PowerShell.Core\Registry::\$Key\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Spotify) {
        Remove-Item Microsoft.PowerShell.Core\Registry::\$Key\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Spotify -Force -Recurse
    }
}

# Clean up log files

Get-ChildItem -Path "$path\*-Spotify-transcript.log" -Recurse | Where-Object {($_.LastWriteTime -lt (Get-Date).AddDays(-30))} | Remove-Item