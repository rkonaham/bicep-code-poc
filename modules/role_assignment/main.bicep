import { roleAssignmentConfig } from 'variables.bicep'

@description('Role assignment settings. See variables.bicep for each field.')
param config roleAssignmentConfig

var roleDefinitionResourceId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  config.roleDefinitionId
)
var principalType = config.?principalType ?? 'ServicePrincipal'

var targetResourceId = {
  containerRegistry: resourceId('Microsoft.ContainerRegistry/registries', config.targetResourceName)
  keyVault: resourceId('Microsoft.KeyVault/vaults', config.targetResourceName)
  openai: resourceId('Microsoft.CognitiveServices/accounts', config.targetResourceName)
}[config.targetResourceType]

// Deterministic name so redeployments update the same assignment instead of failing with RoleAssignmentExists.
var assignmentName = guid(targetResourceId, config.principalResourceId, config.roleDefinitionId)

resource registry 'Microsoft.ContainerRegistry/registries@2025-11-01' existing = if (config.targetResourceType == 'containerRegistry') {
  name: config.targetResourceName
}

resource keyVault 'Microsoft.KeyVault/vaults@2024-11-01' existing = if (config.targetResourceType == 'keyVault') {
  name: config.targetResourceName
}

resource openai 'Microsoft.CognitiveServices/accounts@2025-06-01' existing = if (config.targetResourceType == 'openai') {
  name: config.targetResourceName
}

resource registryAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (config.targetResourceType == 'containerRegistry') {
  name: assignmentName
  scope: registry
  properties: {
    roleDefinitionId: roleDefinitionResourceId
    principalId: config.principalId
    principalType: principalType
    description: config.?description ?? ''
  }
}

resource keyVaultAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (config.targetResourceType == 'keyVault') {
  name: assignmentName
  scope: keyVault
  properties: {
    roleDefinitionId: roleDefinitionResourceId
    principalId: config.principalId
    principalType: principalType
    description: config.?description ?? ''
  }
}

resource openaiAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (config.targetResourceType == 'openai') {
  name: assignmentName
  scope: openai
  properties: {
    roleDefinitionId: roleDefinitionResourceId
    principalId: config.principalId
    principalType: principalType
    description: config.?description ?? ''
  }
}

output roleAssignmentName string = assignmentName
output targetResourceId string = targetResourceId
