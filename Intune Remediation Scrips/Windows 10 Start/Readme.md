# Windows 10 Start

This folder contains a Windows 10 Start Menu layout XML file for use with Microsoft Intune or Group Policy. The XML defines a customized Start Menu layout, specifying the arrangement and grouping of application tiles for end users.

## Contents

- **Windows 10 Start.xml**XML file that configures the Start Menu layout, including:
  - Grouping of standard applications, Office applications, and custom shortcuts.
  - Placement of both UWP apps (like Calculator, Company Portal) and desktop applications (like Outlook, Word, Excel, PowerPoint).
  - Custom tiles for internal resources (e.g., IT Service Portal, Near Miss Reporting, Unit 4).

## Usage

1. **Deploy via Intune or Group Policy**

   - Use the XML file as a Start Menu layout policy in Microsoft Intune or via Group Policy Preferences.
   - Assign to the appropriate user or device groups.
2. **Customize as Needed**

   - Edit the XML to add, remove, or rearrange tiles and groups to fit your organizational needs.
   - Reference application AppUserModelIDs or shortcut paths as required.

## Notes

- The layout is designed for Windows 10 and may not be fully compatible with Windows 11.
- Ensure all referenced shortcuts and applications exist on target devices.
- Always test the layout on a non-production device before wide deployment.

---
