@export()
@description('Inputs for the user_assigned_identity module.')
type userAssignedIdentityConfig = {
  @description('Name of the user-assigned managed identity.')
  identityName: string

  @description('Azure region for the identity.')
  location: string

  @description('Tags applied to the identity.')
  tags: object?
}
