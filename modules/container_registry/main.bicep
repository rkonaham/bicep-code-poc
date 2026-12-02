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

output registryName string = registry.name
output registryId string = registry.id
output loginServer string = registry.properties.loginServer
