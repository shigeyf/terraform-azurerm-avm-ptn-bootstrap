// storage.tf

module "storage_account" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.7.0"

  location                 = var.location
  name                     = var.storage_account_name
  parent_id                = azurerm_resource_group.this.id
  account_kind             = "StorageV2"
  account_replication_type = var.storage_replication_type
  account_tier             = "Standard"
  # Container for Terraform state files
  containers = {
    tfstate = {
      name = var.tfstate_container_name
    }
  }
  # NOTE: CMK is applied externally via azapi_update_resource in main.storage.cmk.tf
  # This avoids circular dependency with Key Vault (which needs SAMI principal_id)
  # The AVM module's ignore_changes on encryption properties prevents drift
  customer_managed_key              = null
  enable_telemetry                  = var.enable_telemetry
  infrastructure_encryption_enabled = true
  # Resource lock (AVM interface - propagated from var.lock)
  lock = var.lock
  # Managed Identity configuration
  # System Assigned MI is used for CMK access to Key Vault
  managed_identities = {
    system_assigned = true
  }
  min_tls_version = "TLS1_2"
  # Network rules: Deny by default (fixed), allow only specified IPs
  network_rules = {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = toset(var.allowed_ip_ranges)
  }
  #------------------------------------------------------------------------------
  # Network Security Configuration
  # - Public access with IP restrictions (Deny by default)
  # - RBAC-only authentication (shared access keys disabled)
  # - AzureServices bypass for platform integration
  #------------------------------------------------------------------------------
  public_network_access_enabled = true
  role_assignments              = var.storage_account_role_assignments
  shared_access_key_enabled     = false # RBAC only - more secure
  tags                          = var.tags
}
