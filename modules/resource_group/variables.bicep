@export()
@description('Inputs for the resource_group module.')
type resourceGroupConfig = {
  @description('Name of the Azure Resource Group.')
  resourceGroupName: string

  @description('Azure region where the Resource Group will be created.')
  location: string

  @description('Tags applied to the Resource Group.')
  tags: object?
}
