@description('Location for all resources.')
var location string = resourceGroup().location

// VM parameters
@description('Name of the virtual machine.')
@maxLength(15)
param vmName string

@description('Size of the virtual machine.')
@allowed([
  'If using Windows image use the below'
  'Standard_D4ads_v5'
])
param vmSize string = 'Standard_D4ads_v5'

@description('Admin username for the virtual machine.')
var adminUsername string = 'vmadmin'

@description('Admin password for the virtual machine.')
@secure()
param adminPassword string

@description('Name for the new OS disk.')
var OSDiskName string = '${vmName}-OSDisk-00'

@description('Type of storage for the OS disk')
var OSDisktype string = 'StandardSSD_LRS'

@description('Name of the storage account for boot diagnostics.')
var storageAccountName string = 'vmbootdiagnosticsacct'

@description('IP address of the virtual machine.')
param IPAddress string

// vm data disk
@description('Name for the new data disk.')
var dataDiskName string = '${vmName}-DataDisk-01'

@description('Size of the data disk in gigabytes.')
param dataDiskSizeGB int

@description('Type of storage for the data disk (e.g., Standard_LRS, Premium_LRS, StandardSSD_LRS, UltraSSD_LRS).')
@allowed([
  'Standard_LRS'
  'StandardSSD_LRS'
  'Premium_LRS'
  'UltraSSD_LRS'
])
param dataDiskStorageType string = 'Standard_LRS'

// Network parameters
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

// Gallery parameters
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
param domainToJoin string = '' // Update with your domain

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

resource dataDisk 'Microsoft.Compute/disks@2021-04-01' = {
  name: dataDiskName
  location: location
  properties: {
    diskSizeGB: dataDiskSizeGB
    creationData: {
      createOption: 'Empty'
    }
  }
  sku: {
    name: dataDiskStorageType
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
      dataDisks: [
        {
          lun: 0
          name: dataDiskName
          createOption: 'Attach'
          managedDisk: {
            id: dataDisk.id
          }
        }
      ]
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
