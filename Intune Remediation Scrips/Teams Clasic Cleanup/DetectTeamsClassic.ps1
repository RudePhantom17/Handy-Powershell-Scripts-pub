#Detection
$TeamsClassic = Test-Path C:\Users\*\AppData\Local\Microsoft\Teams\current\Teams.exe

#Find Teams Classic
if(!$TeamsClassic){
    Write-Host "Found it!"
    exit 0
}else{
    exit 1
}