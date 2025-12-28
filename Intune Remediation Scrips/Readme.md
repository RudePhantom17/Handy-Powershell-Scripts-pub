# Intune Remediation Scripts

This directory contains PowerShell scripts and supporting files used for Microsoft Intune Remediation. These scripts automate detection and remediation tasks across Windows devices managed by Intune.

## Folder Structure

### Application Management
- **Bloatware Removal/**
  - Detects and removes unwanted pre-installed applications
  - Includes detection and removal scripts for various bloatware

- **Devhome/**
  - Manages Dev Home app on Windows 11 23H2
  - Handles detection and removal processes

- **HP Removal/**
  - Removes unwanted HP software and utilities
  - Includes vendor-specific cleanup scripts

- **Removeunwantedapps/**
  - Generic unwanted application removal
  - Configurable application list

### Microsoft Office & Teams
- **Office Templates V1/**
  - Manages Office template paths via registry
  - First version of template management

- **Office Templates V2/**
  - Updated Office template management
  - Enhanced registry configuration

- **Teams/**
  - Personal Teams detection and removal
  - Clean uninstallation procedures

- **Teams Classic Cleanup/**
  - Removes classic Teams version
  - Ensures clean transition to new Teams

### Security & Certificates
- **Cert Delete/**
  - Certificate Authority management
  - Local machine certificate store cleanup

- **DisableDomainCreds/**
  - Domain credential settings management
  - Security policy enforcement

- **Signature Validation/**
  - Windows signature validation
  - Security certificate verification

### System Configuration
- **Fastboot/**
  - Windows Fast Boot management
  - Boot configuration settings

- **HTTP2/**
  - HTTP/2 protocol configuration
  - Network stack optimization

- **IPV4 Over IPV6/**
  - Network protocol prioritization
  - IPv4/IPv6 stack management

### Adobe Products
- **Disable Java and Flash on Adobe Reader/**
  - JavaScript and Flash security settings
  - Adobe Reader configuration

- **Disable JavaScript on Adobe DC/**
  - Adobe Acrobat DC security
  - JavaScript control settings

### System Tools
- **RSAT/**
  - Remote Server Administration Tools
  - Installation and configuration

- **SMBv1/**
  - Legacy protocol management
  - Security enhancement

### User Experience
- **Reboot Notification/**
  - User reboot reminders
  - System uptime management

- **Wallpaper/**
  - Corporate wallpaper deployment
  - Brand consistency maintenance

### Maintenance
- **Sync/**
  - Intune synchronization management
  - Automatic sync scheduling

- **Set Timezone to Automatic/**
  - Time zone configuration
  - Automatic time synchronization

## Implementation Guide

1. **Detection Scripts**
   - Check system state
   - Return compliance status
   - Log detection results

2. **Remediation Scripts**
   - Execute required changes
   - Validate modifications
   - Report remediation status

## Best Practices

- Test all scripts in a controlled environment
- Review logs after deployment
- Monitor success rates
- Update documentation regularly
- Follow change management procedures

## Notes

- Scripts are optimized for various environments
- Each folder contains specific README files
- Regular updates maintain security compliance
- Support available through IT department

---
