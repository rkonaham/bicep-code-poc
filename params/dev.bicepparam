using '../main.bicep'

param environment = 'dev'
param location = 'westus'
param resourceGroupName = 'rg-boardadvisor-dev-01'
param CostCenter = '108480001'
param Portfolio = 'Infrastructure Engineering'
param CreatedBy = 'Perala, Shravya'

param identityName = 'uami-boardadvisor-dev-01'
param keyVaultName = 'kv-boardadvisordev01'
param containerRegistryName = 'acrboardadvisordev01'
param openAiAccountName = 'aoai-app-boardadvisor-dev-01'

param openAiDeployments = [
  {
    name: 'gpt-4o'
    modelName: 'gpt-4o'
    modelVersion: '2024-11-20'
    skuName: 'GlobalStandard'
    capacity: 30
  }
]
