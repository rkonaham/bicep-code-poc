@export()
@description('Resource kinds the role_assignment module can scope an assignment to.')
type roleAssignmentTargetType = 'containerRegistry' | 'keyVault' | 'openai'

@export()
@description('Inputs for the role_assignment module.')
type roleAssignmentConfig = {
  @description('Object ID of the identity receiving the role.')
  principalId: string

  @description('Stable Azure resource ID of the identity receiving the role.')
  principalResourceId: string

  @description('Type of the principal. Defaults to ServicePrincipal (managed identities are service principals).')
  principalType: ('ServicePrincipal' | 'User' | 'Group')?

  @description('Built-in or custom role definition GUID, e.g. 7f951dda-4ed3-4680-a7ca-43fe172d538d for AcrPull.')
  roleDefinitionId: string

  @description('Kind of resource the role is scoped to.')
  targetResourceType: roleAssignmentTargetType

  @description('Name of the target resource in the deployment resource group.')
  targetResourceName: string

  @description('Free-text description shown on the role assignment.')
  description: string?
}
