#Ver
$location = "C:\Program Files\SDP discovery"
# Create Folder location
if ( !(Test-path $location) ) { md -Path $location | Out-Null }

# Copy the XML file
Copy-Item ".\SelfScan.exe" "$location"
Copy-Item ".\run.ps1" "$location"

# Register a new Scheduled Task using the XML
#Register-ScheduledTask -xml (Get-Content "C:\Program Files\BgInfo\BGinfo1hRefresh.xml" | Out-String) -TaskName "BGinfo1hRefresh" -TaskPath "\" -User system
#Register-ScheduledTask -xml (Get-Content "C:\Program Files\BgInfo\BGinfo-getip.xml" | Out-String) -TaskName "BGinfo-getip" -TaskPath "\" -User system