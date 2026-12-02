using '../main.bicep'

param environment = 'dev'
param location = 'westus'
param resourceGroupName = 'rg-boardadvisor-dev-01'
param CostCenter = '108480001'
param Portfolio = 'Infrastructure Engineering'
param CreatedBy = 'Perala, Shravya'

param identityName = 'uami-boardadvisor-dev-01'
param keyVaultName = 'kv-boardadvisordev03'
param containerRegistryName = 'acrboardadvisordev03'
param containerRegistryLocation = 'westus2'
param openAiAccountName = 'aoai-app-boardadvisor-dev-02'

param openAiDeployments = [
  {
    name: 'gpt-4o'
    modelName: 'gpt-4o'
    modelVersion: '2024-11-20'
    skuName: 'GlobalStandard'
    capacity: 1
  }
]
