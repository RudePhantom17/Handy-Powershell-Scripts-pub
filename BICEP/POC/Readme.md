# POC — Azure Bicep VM Deployment Templates

This folder contains PoC Bicep templates and example parameter files for deploying Linux and Windows virtual machines (VMs) in Azure. The structure separates current (V6+) templates from legacy templates and groups Linux/Windows templates into DataDisk and No DataDisk variants.

Keep parameter files secure and validate templates in a POC subscription before deploying to production.

---

## Top-level layout


- `Linux/` — Linux templates
  - `Current/` — V6+ Linux templates (recommended)
    - `DataDisk/` — V6+ templates that include data-disk automation
    - `No DataDisk/` — V6+ templates without data disk
  - `Legacy/` — older templates retained for reference
- `Windows/` — Windows templates
  - `Current/` — V6+ Windows templates (recommended)
    - `DataDisk/` — V6+ Windows templates with data disk
    - `non DataDisk/` — V6+ Windows templates without data disk
  - `Legacy/` — older templates retained for reference

---

## V6+ highlights (recommended for new deployments)

- Security defaults: Trusted Launch, Secure Boot and vTPM enabled (Windows VMs)
- Standardized admin username: `vmadmin` used in templates (password passed as a secure parameter)
- Default OS disk: `StandardSSD_LRS` for improved baseline performance
- Proper extension sequencing (e.g., domain join → agent extensions)

---

## Folder contents (POC tree)

```
POC/
├─ Readme.md
├─ Linux/
│  ├─ Current/
│  │  ├─ DataDisk/
│  │  │  ├─ POC-Standard_Linux_VM_with_data_Disk_V6+.bicep
│  │  │  ├─ POC-Standard_Linux_VM_with_data_Disk_V6+.bicepparam
│  │  │  ├─ POC-Standard_Linux_VM_with_data_Disk_V6+.json
│  │  │  └─ POC-Standard_Linux_VM_with_data_Disk_V6+.parameters.json
│  │  └─ No DataDisk/
│  │     ├─ POC-Standard_Linux_VM_V6+.bicep
│  │     ├─ POC-Standard_Linux_VM_V6+.bicepparam
│  │     ├─ POC-Standard_Linux_VM_V6+.json
│  │     └─ POC-Standard_Linux_VM_V6+.parameters.json
│  └─ Legacy/
│     ├─ DataDisk/
│     │  ├─ POC-Standard_Linux_VM_with_data_Disk.bicep
│     │  ├─ POC-Standard_Linux_VM_with_data_Disk.bicepparam
│     │  ├─ POC-Standard_Linux_VM_with_data_Disk.json
│     │  └─ POC-Standard_Linux_VM_with_data_Disk.parameters.json
│     └─ No DataDisk/
│        ├─ POC-Standard_Linux_VM.bicep
│        ├─ POC-Standard_Linux_VM.bicepparam
│        ├─ POC-Standard_Linux_VM.json
│        └─ POC-Standard_Linux_VM.parameters.json
├─ Windows/
│  ├─ Current/
│  │  ├─ DataDisk/
│  │  │  ├─ POC-Standard_Windows_VM_with_data_Disk-V6+.bicep
│  │  │  ├─ POC-Standard_Windows_VM_with_data_Disk-V6+.bicepparam
│  │  │  ├─ POC-Standard_Windows_VM_with_data_Disk-V6+.json
│  │  │  └─ POC-Standard_Windows_VM_with_data_Disk-V6+.parameters.json
│  │  └─ no DataDisk/
│  │     ├─ POC-Standard_Windows_VM-V6+.bicep
│  │     ├─ POC-Standard_Windows_VM-V6+.bicepparam
│  │     ├─ POC-Standard_Windows_VM-V6+.json
│  │     └─ POC-Standard_Windows_VM-V6+.parameters.json
│  └─ Legacy/
│     ├─ DataDisk/
│     │  ├─ POC-Standard_Windows_VM_with_data_Disk.bicep
│     │  ├─ POC-Standard_Windows_VM_with_data_Disk.bicepparam
│     │  ├─ POC-Standard_Windows_VM_with_data_Disk.json
│     │  └─ POC-Standard_Windows_VM_with_data_Disk.parameters.json
│     └─ no DataDisk/
│        ├─ POC-Standard_Windows_VM.bicep
│        ├─ POC-Standard_Windows_VM.bicepparam
│        ├─ POC-Standard_Windows_VM.json
│        └─ POC-Standard_Windows_VM.parameters.json
```

---

## Linux templates — notes

- V6+ Linux templates under `Linux/Current/` include two variants:
  - DataDisk: detects, partitions, formats and mounts attached data disks and may optionally migrate home directories.
  - No DataDisk: standard Linux VM without extra data disk automation.
- Review the `.bicepparam` files to set image references, disk sizes, and network options.
- Example parameter keys to check:
  - `vmName`, `adminUsername`, `adminPassword` (secure), `IPAddress`, `dataDiskSizeGB`, `dataDiskStorageType`

---

## Windows templates — notes

- V6+ Windows templates are in `Windows/Current/` with two variants:
  - DataDisk: detects, partitions, formats and mounts attached data disks and may optionally migrate home directories.
  - No DataDisk: standard Windows VM without extra data disk automation.
- Windows VMs use `vmadmin` as the default admin user in V6+ templates; pass `adminPassword` securely.
- V6+ templates enable Trusted Launch and related settings by default; review the templates if you need to change these options.

---

## Quick deployment examples

Deploy a V6+ Windows VM with data disk (adjust parameters file as required):

```bash
az deployment group create \
  --resource-group <rg> \
  --template-file Windows/Current/DataDisk/POC-Standard_Windows_VM_with_data_Disk-V6+.bicep \
  --parameters @Windows/Current/DataDisk/POC-Standard_Windows_VM_with_data_Disk-V6+.bicepparam
```

Deploy a V6+ Linux VM with data disk:

```bash
az deployment group create \
  --resource-group <rg> \
  --template-file Linux/Current/DataDisk/POC-Standard_Linux_VM_with_data_Disk_V6+.bicep \
  --parameters @Linux/Current/DataDisk/POC-Standard_Linux_VM_with_data_Disk_V6+.bicepparam
```

Deploy a V6+ Windows VM (no data disk) with PowerShell:

```powershell
New-AzResourceGroupDeployment \
  -ResourceGroupName <rg> \
  -TemplateFile "Windows/Current/non DataDisk/POC-Standard_Windows_VM-V6+.bicep" \
  -TemplateParameterFile "Windows/Current/non DataDisk/POC-Standard_Windows_VM-V6+.bicepparam"
```

---

## Best practices & notes

- Always test in a POC subscription first.
- Keep all sensitive values (passwords, tokens) in secure parameter files or use KeyVault references.
- Use the `Pram notes/vnets and subnets.txt` file to copy allowed vnet/subnet names into parameter files.
