import { keyVaultConfig } from 'variables.bicep'

@description('Key Vault settings. See variables.bicep for each field.')
param config keyVaultConfig

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: config.keyVaultName
  location: config.location
  tags: config.?tags ?? {}
  properties: {
    tenantId: config.?tenantId ?? tenant().tenantId
    sku: {
      family: 'A'
      name: config.?skuName ?? 'premium'
    }
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enablePurgeProtection: true
    softDeleteRetentionInDays: config.?softDeleteRetentionInDays ?? 90
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    publicNetworkAccess: 'Disabled'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: []
      virtualNetworkRules: []
    }
  }
}

output keyVaultName string = keyVault.name
output keyVaultId string = keyVault.id
output keyVaultUri string = keyVault.properties.vaultUri
