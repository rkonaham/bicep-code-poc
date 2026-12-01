@export()
@description('Inputs for the container_registry module.')
type containerRegistryConfig = {
  @description('Globally unique registry name (5-50 alphanumerics).')
  @minLength(5)
  @maxLength(50)
  registryName: string

  @description('Azure region for the registry.')
  location: string

  @description('Registry SKU. Private endpoints and network rules require Premium. Defaults to Premium.')
  skuName: ('Basic' | 'Standard' | 'Premium')?

  @description('Tags applied to the registry.')
  tags: object?
}
