using '../main.bicep'

param environment = 'dev'
param location = 'westus2'
param resourceGroupName = 'rg-boardadvisor-dev-01'
param CostCenter = '108480001'
param Portfolio = 'Infrastructure Engineering'
param CreatedBy = 'Perala, Shravya'

param identityName = 'uami-boardadvisor-dev-01'
param keyVaultName = 'kv-boardadvisordev03'
param containerRegistryName = 'acrboardadvisordev03'
param containerRegistryLocation = 'westus2'
param openAiAccountName = 'aoai-app-boardadvisor-dev-02'