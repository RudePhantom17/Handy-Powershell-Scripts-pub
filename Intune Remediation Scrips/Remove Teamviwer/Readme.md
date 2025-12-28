# TeamViewer Removal Scripts

PowerShell scripts to audit and uninstall TeamViewer from Windows systems.

## Available Scripts

### 1. Remove-Teamviwer.ps1 (Full Version)
Full-featured script with audit and uninstall capabilities.

Features:
- Audit mode to check TeamViewer installation status
- Uninstall mode to completely remove TeamViewer
- Detailed logging of all operations

Usage:
```powershell
# To check if TeamViewer is installed
.\Remove-Teamviwer.ps1 -Audit

# To uninstall TeamViewer
.\Remove-Teamviwer.ps1 -Uninstall
```

### 2. Uninstall-TeamViewer-Simple.ps1
Simplified version focused only on uninstallation.

Features:
- Direct uninstallation without parameters
- Detailed logging
- Silent uninstallation support

Usage:
```powershell
# Run the script to uninstall TeamViewer
.\Uninstall-TeamViewer-Simple.ps1
```

## Log Files

Both scripts create logs in `C:\temp` with the filename format:
`TeamViewerUninstallLog-MM.dd.yyyy-HH_mm_ss.txt`

## Requirements

- Windows PowerShell 5.1 or higher
- Administrative privileges

## Credits

- Original concept based on solutions shared in [Reddit MSP Community](https://www.reddit.com/r/msp/comments/1dpvw8b/comment/lakxkkc/)
- Script modifications and improvements by IT Team
- Original repository: [dweger-scripts/Uninstall-Teamviewer](https://github.com/dweger-scripts/Uninstall-Teamviewer)

## License

These scripts are provided "as is", without warranty of any kind.
