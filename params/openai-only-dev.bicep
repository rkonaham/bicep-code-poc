
targetScope = 'resourceGroup'

module openai '../modules/openai/main.bicep' = {
  name: 'openai-dev-retry-01'
  params: {
    config: {
      accountName: 'aoai-app-boardadvisor-dev-01'
      location: 'westus'
      tags: {
        CostCenter: '108480001'
        Portfolio: 'Infrastructure Engineering'
        CreatedBy: 'Perala, Shravya'
        environment: 'dev'
      }
      deployments: [
        {
          name: 'gpt-4o'
          modelName: 'gpt-4o'
          modelVersion: '2024-11-20'
          skuName: 'GlobalStandard'
          capacity: 30
        }
      ]
    }
  }
}
