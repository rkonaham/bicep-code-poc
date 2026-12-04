@export()
@description('Private endpoint for a container registry. The network interface is created by Azure.')
type containerRegistryPrivateEndpoint = {
  @description('Private endpoint name, for example pe-acrboardadvisordev03.')
  name: string

  @description('Region of the private endpoint. Must match the virtual network, which can differ from the registry region.')
  location: string

  @description('Resource ID of the subnet that hosts the private endpoint.')
  subnetId: string

  @description('Name of the network interface Azure creates for the private endpoint. Defaults to <name>-nic.')
  networkInterfaceName: string?
}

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

  @description('Private endpoint on an existing subnet. Omit to leave the registry without one.')
  privateEndpoint: containerRegistryPrivateEndpoint?
}
