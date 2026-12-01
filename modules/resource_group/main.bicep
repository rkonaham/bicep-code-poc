targetScope = 'subscription'

import { resourceGroupConfig } from 'variables.bicep'

@description('Resource group settings. See variables.bicep for each field.')
param config resourceGroupConfig

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: config.resourceGroupName
  location: config.location
  tags: config.?tags ?? {}
}

output resourceGroupName string = rg.name
output resourceGroupId string = rg.id
