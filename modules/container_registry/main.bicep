import { containerRegistryConfig } from 'variables.bicep'

@description('Container registry settings. See variables.bicep for each field.')
param config containerRegistryConfig

resource registry 'Microsoft.ContainerRegistry/registries@2026-11-01' = {
  name: config.registryName
  location: config.location
  tags: config.?tags ?? {}
  sku: {
    name: config.?skuName ?? 'Premium'
  }
  properties: {
    adminUserEnabled: false
    anonymousPullEnabled: false
    dataEndpointEnabled: false
    encryption: {
      status: 'disabled'
    }
    endpointProtocol: 'IPv4'
    networkRuleBypassAllowedForTasks: false
    networkRuleBypassOptions: 'AzureServices'
    networkRuleSet: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    policies: {
      azureADAuthenticationAsArmPolicy: {
        status: 'enabled'
      }
      exportPolicy: {
        status: 'enabled'
      }
      quarantinePolicy: {
        status: 'disabled'
      }
      retentionPolicy: {
        days: 7
        status: 'disabled'
      }
      trustPolicy: {
        status: 'disabled'
        type: 'Notary'
      }
    }
    publicNetworkAccess: 'Disabled'
    regionalEndpoints: 'Disabled'
    roleAssignmentMode: 'LegacyRegistryPermissions'
    // Fixed after creation. acrboardadvisordev03 is already Enabled; an empty
    // value is treated as a change and Azure rejects it.
    zoneRedundancy: 'Enabled'
  }
}

// Azure creates the NIC (two dynamic IPv4 addresses for the registry group).
// Do not declare Microsoft.Network/networkInterfaces; that NIC is owned by this endpoint.
var privateEndpointName = config.?privateEndpoint.?name ?? ''
var privateEndpointLocation = config.?privateEndpoint.?location ?? config.location
var privateEndpointSubnetId = config.?privateEndpoint.?subnetId ?? ''
var privateEndpointNicName = config.?privateEndpoint.?networkInterfaceName ?? '${privateEndpointName}-nic'
var deployPrivateEndpoint = !empty(privateEndpointName)

resource registryPrivateEndpoint 'Microsoft.Network/privateEndpoints@2025-09-01' = if (deployPrivateEndpoint) {
  name: privateEndpointName
  location: privateEndpointLocation
  properties: {
    customNetworkInterfaceName: privateEndpointNicName
    subnet: {
      id: privateEndpointSubnetId
    }
    ipConfigurations: []
    manualPrivateLinkServiceConnections: []
    ipVersionType: 'IPv4'
    privateLinkServiceConnections: [
      {
        name: privateEndpointName
        properties: {
          privateLinkServiceId: registry.id
          groupIds: [
            'registry'
          ]
          privateLinkServiceConnectionState: {
            status: 'Approved'
            description: 'Auto-Approved'
            actionsRequired: 'None'
          }
        }
      }
    ]
  }
}

output registryName string = registry.name
output registryId string = registry.id
output loginServer string = registry.properties.loginServer
output privateEndpointId string = registryPrivateEndpoint.?id ?? ''
output privateEndpointNetworkInterfaceName string = deployPrivateEndpoint ? privateEndpointNicName : ''
