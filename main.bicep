// Board Advisor (BOA) add-ons: resource group, managed identity, Key Vault, Container Registry,
// Azure OpenAI and the identity's role assignments. One parameter file per environment under params/.
//
//   az deployment sub create -l westus2 -f main.bicep -p params/dev.bicepparam
//
// Subscription-scoped so a single command creates the resource group and everything in it.
// Requires Owner (or Contributor + User Access Administrator) on the target subscription,
// because the template creates role assignments.
targetScope = 'subscription'

import { openAiModelDeployment } from 'modules/openai/variables.bicep'

@description('Deployment environment. GitHub Environments use the same values.')
@allowed([
  'dev'
  'staging'
  'production'
])
param environment string

@description('Azure region for the resource group and its resources.')
param location string = 'westus'

@description('Resource group name.')
param resourceGroupName string

@description('Cost center tag.')
param CostCenter string

@description('Portfolio tag.')
param Portfolio string

@description('CreatedBy tag.')
param CreatedBy string

@description('User-assigned managed identity name.')
param identityName string

@description('Globally unique Key Vault name (3-24 alphanumerics and hyphens).')
@minLength(3)
@maxLength(24)
param keyVaultName string

@description('Region of an existing Key Vault. Location cannot change after the vault is created.')
param keyVaultLocation string = location

@description('Globally unique Container Registry name (5-50 alphanumerics).')
@minLength(5)
@maxLength(50)
param containerRegistryName string

@description('Region of an existing registry. Location cannot change after the registry is created.')
param containerRegistryLocation string = location

@description('Private endpoint name for the container registry. Empty skips the private endpoint.')
param containerRegistryPrivateEndpointName string = ''

@description('Region of the container registry private endpoint. Must match the virtual network.')
param containerRegistryPrivateEndpointLocation string = location

@description('Existing virtual network for the container registry private endpoint.')
param containerRegistryVirtualNetworkName string = ''

@description('Resource group of the container registry virtual network. Defaults to the deployment resource group.')
param containerRegistryVirtualNetworkResourceGroupName string = resourceGroupName

@description('Subnet on the virtual network for the container registry private endpoint.')
param containerRegistryPrivateEndpointSubnetName string = 'default'

@description('Azure OpenAI account name. Also used as the custom subdomain, so it must be globally unique.')
param openAiAccountName string

@description('Region of an existing Azure OpenAI account. Location cannot change after the account is created.')
param openAiLocation string = location

@description('Model deployments to create on the Azure OpenAI account.')
param openAiDeployments openAiModelDeployment[] = []

var tags = {
  CostCenter: CostCenter
  Portfolio: Portfolio
  CreatedBy: CreatedBy
  environment: environment
}

// Built-in role definition IDs.
var roles = {
  acrPull: '7f951dda-4ed3-4680-a7ca-43fe172d538d'
  keyVaultSecretsUser: '4633458b-17de-408a-b874-0445c86b69e6'
}

// Modules live in modules/ for now. When they move to the module repo, change each path to
// .modules/<module>-vX.Y.Z/modules/<module>/main.bicep and scripts/fetch-modules.sh pulls that tag.

module resourceGroup 'modules/resource_group/main.bicep' = {
  name: 'resource_group-${environment}-01'
  params: {
    config: {
      resourceGroupName: resourceGroupName
      location: location
      tags: tags
    }
  }
}

module identity 'modules/user_assigned_identity/main.bicep' = {
  name: 'user_assigned_identity-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: {
      identityName: identityName
      location: location
      tags: tags
    }
  }
  dependsOn: [
    resourceGroup
  ]
}

module keyVault 'modules/key_vault/main.bicep' = {
  name: 'key_vault-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: {
      keyVaultName: keyVaultName
      location: keyVaultLocation
      tags: tags
    }
  }
  dependsOn: [
    resourceGroup
  ]
}

var containerRegistryBaseConfig = {
  registryName: containerRegistryName
  location: containerRegistryLocation
  tags: tags
}

module containerRegistry 'modules/container_registry/main.bicep' = {
  name: 'container_registry-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: empty(containerRegistryPrivateEndpointName) ? containerRegistryBaseConfig : union(containerRegistryBaseConfig, {
      privateEndpoint: {
        name: containerRegistryPrivateEndpointName
        location: containerRegistryPrivateEndpointLocation
        subnetId: resourceId(containerRegistryVirtualNetworkResourceGroupName, 'Microsoft.Network/virtualNetworks/subnets', containerRegistryVirtualNetworkName, containerRegistryPrivateEndpointSubnetName)
        networkInterfaceName: '${containerRegistryPrivateEndpointName}-nic'
      }
    })
  }
  dependsOn: [
    resourceGroup
  ]
}

module openai 'modules/openai/main.bicep' = {
  name: 'openai-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: {
      accountName: openAiAccountName
      location: openAiLocation
      deployments: openAiDeployments
      tags: tags
    }
  }
  dependsOn: [
    resourceGroup
  ]
}

module acrPullAssignment 'modules/role_assignment/main.bicep' = {
  name: 'role_assignment-acrpull-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: {
      principalId: identity.outputs.principalId
      principalResourceId: identity.outputs.identityId
      roleDefinitionId: roles.acrPull
      targetResourceType: 'containerRegistry'
      targetResourceName: containerRegistry.outputs.registryName
      description: 'AcrPull for ${identityName}'
    }
  }
}

module keyVaultSecretsUserAssignment 'modules/role_assignment/main.bicep' = {
  name: 'role_assignment-kvsecretsuser-${environment}'
  scope: az.resourceGroup(resourceGroupName)
  params: {
    config: {
      principalId: identity.outputs.principalId
      principalResourceId: identity.outputs.identityId
      roleDefinitionId: roles.keyVaultSecretsUser
      targetResourceType: 'keyVault'
      targetResourceName: keyVault.outputs.keyVaultName
      description: 'Key Vault Secrets User for ${identityName}'
    }
  }
}

output resourceGroupName string = resourceGroup.outputs.resourceGroupName
output identityClientId string = identity.outputs.clientId
output identityPrincipalId string = identity.outputs.principalId
output keyVaultUri string = keyVault.outputs.keyVaultUri
output containerRegistryLoginServer string = containerRegistry.outputs.loginServer
output containerRegistryPrivateEndpointId string = containerRegistry.outputs.privateEndpointId
output openAiEndpoint string = openai.outputs.endpoint
output identityId string = identity.outputs.identityId
output keyVaultId string = keyVault.outputs.keyVaultId
output containerRegistryId string = containerRegistry.outputs.registryId
output openAiId string = openai.outputs.accountId
