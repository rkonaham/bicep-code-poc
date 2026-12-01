import { openAiConfig } from 'variables.bicep'

@description('Azure OpenAI settings. See variables.bicep for each field.')
param config openAiConfig

resource openaiAccount 'Microsoft.CognitiveServices/accounts@2026-07-01' = {
  name: config.accountName
  location: config.location
  kind: 'OpenAI'
  tags: config.?tags ?? {}
  sku: {
    name: 'S0'
  }
  properties: {
    allowProjectManagement: false
    apiProperties: {}
    customSubDomainName: config.accountName
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Disabled'
    storedCompletionsDisabled: false
  }
}

resource defenderSettings 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-07-01' = {
  parent: openaiAccount
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    modelDeployments
  ]
}

// Model deployments on one account must be created one at a time.
@batchSize(1)
resource modelDeployments 'Microsoft.CognitiveServices/accounts/deployments@2026-07-01' = [
  for deployment in config.?deployments ?? []: {
    parent: openaiAccount
    name: deployment.name
    sku: {
      name: deployment.?skuName ?? 'GlobalStandard'
      capacity: deployment.capacity
    }
    properties: {
      model: {
        format: 'OpenAI'
        name: deployment.modelName
        version: deployment.modelVersion
      }
      raiPolicyName: deployment.?raiPolicyName ?? 'Microsoft.DefaultV2'
      versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
    }
  }
]

output accountName string = openaiAccount.name
output accountId string = openaiAccount.id
output endpoint string = openaiAccount.properties.endpoint
