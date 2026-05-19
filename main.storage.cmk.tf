# main.storage.cmk.tf

# Apply CMK to Storage Account using azapi_update_resource
# The CMK key is created inside module.key_vault via the 'keys' variable
# which benefits from the internal RBAC wait mechanism.
resource "azapi_update_resource" "storage_cmk" {
  count = var.enable_cmk ? 1 : 0

  resource_id = module.storage_account.resource_id
  type        = "Microsoft.Storage/storageAccounts@2023-05-01"
  body = {
    properties = {
      encryption = {
        keySource = "Microsoft.Keyvault"
        keyvaultproperties = {
          keyname     = var.customer_managed_key_name
          keyvaulturi = module.key_vault.uri
        }
      }
    }
  }
  read_headers   = var.enable_telemetry ? { "User-Agent" : local.avm_azapi_header } : null
  update_headers = var.enable_telemetry ? { "User-Agent" : local.avm_azapi_header } : null

  depends_on = [module.key_vault]
}
