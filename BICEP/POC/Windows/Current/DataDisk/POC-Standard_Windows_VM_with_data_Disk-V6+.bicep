@description('Location for all resources.')
var location string = resourceGroup().location

// VM parameters and Vars
@description('Name of the virtual machine.')
@maxLength(15)
param vmName string = ''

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
var OSDisktype string = 'StandardSSD_LRS'

@description('Name of the storage account for boot diagnostics.')
var storageAccountName string = 'vmbootdiagnosticsacct' // Update with your storage account name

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
  'r'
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

// build Process

// Get the existing virtual network
resource virtualNetwork 'Microsoft.Network/virtualNetworks@2021-05-01' existing = {
  scope: resourceGroup(vnetSubscriptionId, vnetResourceGroupName)
  name: virtualNetworkName
}

// Get the existing subnet
resource subnet 'Microsoft.Network/virtualNetworks/subnets@2021-05-01' existing = {
  parent: virtualNetwork
  name: subnetName
}

// Create the network interface
resource networkInterface 'Microsoft.Network/networkInterfaces@2021-05-01' = {
  name: 'nic-${vmName}-00' // Naming the NIC based on the VM name
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: subnet.id // Referencing the existing subnet
          }
          privateIPAllocationMethod: 'Static' // Setting a static private IP
          privateIPAddress: IPAddress
        }
      }
    ]
  }
}

// Create the data disk
resource dataDisk 'Microsoft.Compute/disks@2021-04-01' = {
  name: dataDiskName
  location: location
  properties: {
    diskSizeGB: dataDiskSizeGB
    creationData: {
      createOption: 'Empty' // Creating an empty disk
    }
  }
  sku: {
    name: dataDiskStorageType
  }
}

// Create the VM
resource virtualMachine 'Microsoft.Compute/virtualMachines@2021-07-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    storageProfile: {
      // Storage profile configuration
      imageReference: {
        id: '/subscriptions/${gallerySubscriptionId}/resourceGroups/${galleryResourceGroupName}/providers/Microsoft.Compute/galleries/${galleryName}/images/${imageName}/versions/${versionName}'
      } // Using the specified image from the Compute Gallery
      osDisk: {
        name: OSDiskName
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: OSDisktype
        }
      }
      dataDisks: [
        // Attaching the data disk to the VM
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
      // OS profile configuration
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        provisionVMAgent: true
      }
    }
    networkProfile: {
      // Network profile configuration
      networkInterfaces: [
        {
          id: networkInterface.id
        }
      ]
    }
    securityProfile: {
      // Enabling Trusted Launch security features
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      // Enabling boot diagnostics
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://${storageAccountName}.blob.${environment().suffixes.storage}'
      }
    }
  }
}

// Add domain join extension to the VM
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

// Add Windows Update extension to run system updates
resource windowsUpdateExtension 'Microsoft.Compute/virtualMachines/extensions@2021-07-01' = {
  name: 'windowsupdate'
  parent: virtualMachine
  location: location
  dependsOn: [
    domainJoinExtension // Ensure domain join is complete before running updates
  ]
  properties: {
    publisher: 'Microsoft.Compute'
    type: 'WindowsUpdateAgent'
    typeHandlerVersion: '2.4'
    autoUpgradeMinorVersion: true
    settings: {
      settings: {
        windowsUpdateSetting: 'Always'
        // Install all available Windows updates
        categories: [
          'Definition Update'
          'Feature Pack'
          'Security Update'
          'Update Rollup'
          'Critical Update'
          'Update'
          'Service Pack'
        ]
        // Reboot if required after installing updates
        rebootSetting: 'IfRequired'
      }
    }
  }
}
