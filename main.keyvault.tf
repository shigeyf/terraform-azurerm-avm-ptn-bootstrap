// keyvault.tf

module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.10.2"

  location                        = var.location
  name                            = var.key_vault_name
  resource_group_name             = azurerm_resource_group.this.name
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  enable_telemetry                = var.enable_telemetry
  enabled_for_deployment          = var.keyvault_enabled_for_deployment
  enabled_for_disk_encryption     = var.keyvault_enabled_for_disk_encryption
  enabled_for_template_deployment = var.keyvault_enabled_for_template_deployment
  # Customer Managed Key for Storage Account encryption
  # Created inside the module to benefit from internal RBAC wait mechanism
  keys = var.enable_cmk ? {
    storage_cmk = {
      name     = var.customer_managed_key_name
      key_type = var.customer_managed_key_policy.key_type
      key_size = var.customer_managed_key_policy.key_type == "RSA" ? var.customer_managed_key_policy.key_size : null
      curve    = var.customer_managed_key_policy.key_type == "EC" ? var.customer_managed_key_policy.curve_type : null
      key_opts = ["decrypt", "encrypt", "sign", "unwrapKey", "verify", "wrapKey"]

      rotation_policy = {
        automatic = {
          time_after_creation = var.customer_managed_key_policy.rotation_period
          time_before_expiry  = var.customer_managed_key_policy.rotate_before_expiry
        }
        expire_after         = var.customer_managed_key_policy.expire_after
        notify_before_expiry = var.customer_managed_key_policy.notify_before_expiry
      }
    }
  } : {}
  # Resource lock (AVM interface - propagated from var.lock)
  lock = var.lock
  network_acls = {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = toset(var.allowed_ip_ranges)
  }
  #------------------------------------------------------------------------------
  # Network Security Configuration
  # - Public access with IP restrictions (Deny by default)
  # - AzureServices bypass for platform integration
  #------------------------------------------------------------------------------
  public_network_access_enabled = true
  purge_protection_enabled      = local.keyvault_purge_protection_enabled
  # Role assignments including SAMI for CMK access
  role_assignments = merge(
    var.enable_cmk ? {
      storage_sami_crypto_user = {
        role_definition_id_or_name = "Key Vault Crypto User"
        principal_id               = module.storage_account.resource.identity[0].principal_id
      }
    } : {},
    var.key_vault_role_assignments
  )
  sku_name                   = "standard"
  soft_delete_retention_days = local.keyvault_purge_protection_enabled ? var.keyvault_soft_delete_retention_days : null
  tags                       = var.tags
  wait_for_rbac_before_key_operations = {
    create = var.keyvault_rbac_propagation_wait_duration
  }
  wait_for_rbac_before_secret_operations = {
    create = var.keyvault_rbac_propagation_wait_duration
  }

  # Key Vault depends on Storage Account when CMK is enabled
  # to get the SAMI principal_id for role assignment
  depends_on = [
    module.storage_account,
  ]
}
