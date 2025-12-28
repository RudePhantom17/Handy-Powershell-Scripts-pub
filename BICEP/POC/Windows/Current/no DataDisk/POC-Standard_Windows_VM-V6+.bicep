@description('Location for all resources.')
var location string = resourceGroup().location

// VM parameters and Vars
@description('Name of the virtual machine.')
@maxLength(15)
param vmName string

@description('Size of the virtual machine.')
@allowed([
  'If using Windows image use the below'
  'Standard_D4als_v6'
])
param vmSize string = 'Standard_D4als_v6'

@description('Admin username for the virtual machine.')
var adminUsername string = 'vmadmin'

@description('Admin password for the virtual machine.')
@secure()
param adminPassword string

@description('Name for the new OS disk.')
var OSDiskName string = '${vmName}-OSDisk-00'

@description('Type of storage for the OS disk')
@allowed([
  'StandardSSD_LRS'
  'Premium_LRS'
])
param OSDisktype string = 'StandardSSD_LRS'

@description('Name of the storage account for boot diagnostics.')
var storageAccountName string = 'vmbootdiagnosticsacct'

@description('IP address of the virtual machine.')
param IPAddress string

// Network parameters and Vars
@description('ID of the subscription where the virtual network is located.')
var vnetSubscriptionId string = 'your-subscription-id-here' // Update with your subscription ID

@description('Name of the resource group containing the virtual network.')
@allowed([
  ''
])
param vnetResourceGroupName string

@description('Name of the existing virtual network.')
@allowed([
  ''
])
param virtualNetworkName string

@description('Name of the existing subnet within the virtual network.')
@allowed([
  ''
])
param subnetName string

// Gallery parameters and Vars
@description('ID of the subscription where the Compute Gallery is located.')
var gallerySubscriptionId string = 'your-subscription-id-here' // Update with your subscription ID

@description('Name of the resource group containing the gallery.')
var galleryResourceGroupName string = 'rg-region-it-os-images' // Update with your gallery resource group

@description('Name of the gallery containing the image.')
var galleryName string = 'COMPANY_Images' // Update with your gallery name

@description('Name of the image within the gallery.')
@allowed([
  ''
])
param imageName string

@description('Version of the image. - type in latest to always use the latest version')
param versionName string = 'latest'

// Add to domain
@description('Active Directory domain to join (e.g., company.local)')
@allowed([
  ''
])
param domainToJoin string = 'company.local' // Update with your domain

@description('Username for domain join (e.g., DOMAIN\\user)')
param domainJoinUsername string

@description('Password for domain join user')
@secure()
param domainJoinPassword string

@description('OU path for the computer account (optional)')
@allowed([
  ''
])
param ouPath string = ''

// backup
@description('Backup configuration for the virtual machine.')
param enableBackup bool = true

@description('Resource group of the Recovery Services vault to use for backup.')
var recoveryVaultResourceGroup string = '' // Update with your backup resource group

@description('Name of the Recovery Services vault to use for backup.')
var recoveryVaultName string = '' // Update with your vault name

@description('Backup policy name.')
@allowed([
  ''
])
param backupPolicyName string = ''

// build Process
resource virtualNetwork 'Microsoft.Network/virtualNetworks@2021-05-01' existing = {
  scope: resourceGroup(vnetSubscriptionId, vnetResourceGroupName)
  name: virtualNetworkName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2021-05-01' existing = {
  parent: virtualNetwork
  name: subnetName
}

resource networkInterface 'Microsoft.Network/networkInterfaces@2021-05-01' = {
  name: 'nic-${vmName}-00'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: subnet.id
          }
          privateIPAllocationMethod: 'Static'
          privateIPAddress: IPAddress
        }
      }
    ]
  }
}

resource virtualMachine 'Microsoft.Compute/virtualMachines@2021-07-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    storageProfile: {
      imageReference: {
        id: '/subscriptions/${gallerySubscriptionId}/resourceGroups/${galleryResourceGroupName}/providers/Microsoft.Compute/galleries/${galleryName}/images/${imageName}/versions/${versionName}'
      }
      osDisk: {
        name: OSDiskName
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: OSDisktype // Setting the OS disk to Standard SSD
        }
      }
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        provisionVMAgent: true
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: networkInterface.id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://${storageAccountName}.blob.${environment().suffixes.storage}'
      }
    }
  }
}

resource domainJoinExtension 'Microsoft.Compute/virtualMachines/extensions@2021-07-01' = {
  name: 'joindomain'
  parent: virtualMachine
  location: location
  properties: {
    publisher: 'Microsoft.Compute'
    type: 'JsonADDomainExtension'
    typeHandlerVersion: '1.3'
    autoUpgradeMinorVersion: true
    settings: {
      Name: domainToJoin
      OUPath: ouPath
      User: domainJoinUsername
      Restart: 'true'
      Options: 3
    }
    protectedSettings: {
      Password: domainJoinPassword
    }
  }
}

// Reference existing Recovery Services vault
resource recoveryVault 'Microsoft.RecoveryServices/vaults@2025-02-01' existing = {
  name: recoveryVaultName
  scope: resourceGroup(vnetSubscriptionId, recoveryVaultResourceGroup)
}

// Reference backup fabric
resource backupFabric 'Microsoft.RecoveryServices/vaults/backupFabrics@2025-02-01' existing = {
  parent: recoveryVault
  name: 'Azure'
}

// Reference backup policy in the vault (also in the other resource group)
resource recoveryPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2025-02-01' existing = {
  parent: recoveryVault
  name: backupPolicyName
}

// Reference existing protection container for the VM
resource protectionContainer 'Microsoft.RecoveryServices/vaults/backupFabrics/protectionContainers@2025-02-01' existing = {
  parent: backupFabric
  name: 'IaasVMContainer;iaasvmcontainerv2;${resourceGroup().name};${vmName}'
}

// Protected item for the VM
resource protectedItem 'Microsoft.RecoveryServices/vaults/backupFabrics/protectionContainers/protectedItems@2025-02-01' = if (enableBackup) {
  parent: protectionContainer
  location: location
  name: 'VM;${vmName}'
  properties: {
    protectedItemType: 'Microsoft.Compute/virtualMachines'
    sourceResourceId: virtualMachine.id
    policyId: recoveryPolicy.id
  }
}
