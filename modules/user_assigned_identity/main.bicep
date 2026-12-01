import { userAssignedIdentityConfig } from 'variables.bicep'

@description('Managed identity settings. See variables.bicep for each field.')
param config userAssignedIdentityConfig

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  name: config.identityName
  location: config.location
  tags: config.?tags ?? {}
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

output identityName string = identity.name
output identityId string = identity.id
output principalId string = identity.properties.principalId
output clientId string = identity.properties.clientId
