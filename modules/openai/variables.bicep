@export()
@description('A model deployment on the Azure OpenAI account.')
type openAiModelDeployment = {
  @description('Deployment name used by callers, e.g. gpt-4o.')
  name: string

  @description('Model name, e.g. gpt-4o.')
  modelName: string

  @description('Model version, e.g. 2024-11-20.')
  modelVersion: string

  @description('Deployment SKU. Defaults to GlobalStandard.')
  skuName: ('Standard' | 'GlobalStandard' | 'DataZoneStandard' | 'ProvisionedManaged' | 'GlobalProvisionedManaged')?

  @description('Capacity in thousands of tokens per minute (or PTUs for provisioned SKUs).')
  capacity: int

  @description('Content filter (RAI) policy. Defaults to Microsoft.DefaultV2.')
  raiPolicyName: string?
}

@export()
@description('Inputs for the openai module.')
type openAiConfig = {
  @description('Azure OpenAI account name. Also used as the custom subdomain.')
  @minLength(2)
  @maxLength(64)
  accountName: string

  @description('Azure region for the account.')
  location: string

  @description('Model deployments to create on the account. Defaults to none.')
  deployments: openAiModelDeployment[]?

  @description('Tags applied to the account.')
  tags: object?
}
