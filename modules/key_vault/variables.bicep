@export()
@description('Inputs for the key_vault module.')
type keyVaultConfig = {
  @description('Globally unique Key Vault name (3-24 alphanumerics and hyphens).')
  @minLength(3)
  @maxLength(24)
  keyVaultName: string

  @description('Azure region for the Key Vault.')
  location: string

  @description('Key Vault SKU. Defaults to premium.')
  skuName: ('standard' | 'premium')?

  @description('Entra ID tenant that authenticates requests. Defaults to the deploying subscription tenant.')
  tenantId: string?

  @description('Soft-delete retention in days (7-90). Can only be set when the vault is created. Defaults to 90.')
  @minValue(7)
  @maxValue(90)
  softDeleteRetentionInDays: int?

  @description('Tags applied to the Key Vault.')
  tags: object?
}
