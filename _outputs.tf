# _outputs.tf
# AVM Standard Outputs
# See: https://azure.github.io/Azure-Verified-Modules/specs/tf/res/#outputs

# -----------------------------------------------------------------------------
# Backend Configuration Output
# -----------------------------------------------------------------------------
output "backend_config" {
  description = "Backend configuration for Terraform state. Use this to configure remote state for other Terraform configurations."
  value = {
    resource_group_name  = azurerm_resource_group.this.name
    storage_account_name = module.storage_account.name
    container_name       = var.tfstate_container_name
    use_azuread_auth     = true
  }
}

output "cmk_key_id" {
  description = "The resource ID of the Customer Managed Key (CMK)."
  value       = var.enable_cmk ? module.key_vault.keys["storage_cmk"].id : null
}

# -----------------------------------------------------------------------------
# CMK Outputs (Customer Managed Key)
# -----------------------------------------------------------------------------
output "cmk_key_name" {
  description = "The name of the Customer Managed Key (CMK) for Storage Account encryption."
  value       = var.enable_cmk ? var.customer_managed_key_name : null
}

output "customer_managed_key" {
  description = "The Customer Managed Key (CMK) object for Storage Account encryption."
  value = var.enable_cmk ? {
    name                    = var.customer_managed_key_name
    id                      = module.key_vault.keys["storage_cmk"].id
    versionless_id          = module.key_vault.keys["storage_cmk"].versionless_id
    resource_id             = module.key_vault.keys["storage_cmk"].resource_id
    resource_versionless_id = module.key_vault.keys["storage_cmk"].resource_versionless_id
  } : null
}

output "key_vault" {
  description = "The Key Vault object containing all exported attributes from the AVM module."
  value = {
    resource_id = module.key_vault.resource_id
    name        = module.key_vault.name
    uri         = module.key_vault.uri
  }
}

output "key_vault_id" {
  description = "The resource ID of the Key Vault."
  value       = module.key_vault.resource_id
}

# -----------------------------------------------------------------------------
# Key Vault Outputs
# -----------------------------------------------------------------------------
output "key_vault_name" {
  description = "The name of the Key Vault."
  value       = module.key_vault.name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault."
  value       = module.key_vault.uri
}

output "name" {
  description = "The name of the primary resource (resource group)."
  value       = azurerm_resource_group.this.name
}

output "resource_group" {
  description = "The resource group object containing all attributes."
  value = {
    id       = azurerm_resource_group.this.id
    name     = azurerm_resource_group.this.name
    location = azurerm_resource_group.this.location
    tags     = azurerm_resource_group.this.tags
  }
}

output "resource_group_id" {
  description = "The resource ID of the resource group."
  value       = azurerm_resource_group.this.id
}

# -----------------------------------------------------------------------------
# Resource Group Outputs
# -----------------------------------------------------------------------------
output "resource_group_name" {
  description = "The name of the resource group."
  value       = azurerm_resource_group.this.name
}

# -----------------------------------------------------------------------------
# Primary Resource Outputs (Resource Group)
# -----------------------------------------------------------------------------
output "resource_id" {
  description = "The resource ID of the primary resource (resource group)."
  value       = azurerm_resource_group.this.id
}

output "storage_account" {
  description = "The storage account object containing all exported attributes from the AVM module."
  value = {
    resource_id                     = module.storage_account.resource_id
    name                            = module.storage_account.name
    fqdn                            = module.storage_account.fqdn
    system_assigned_mi_principal_id = try(module.storage_account.system_assigned_mi_principal_id, null)
  }
}

output "storage_account_id" {
  description = "The resource ID of the storage account."
  value       = module.storage_account.resource_id
}

# -----------------------------------------------------------------------------
# Storage Account Outputs
# -----------------------------------------------------------------------------
output "storage_account_name" {
  description = "The name of the storage account."
  value       = module.storage_account.name
}

output "storage_account_primary_blob_endpoint" {
  description = "The primary blob endpoint of the storage account."
  value       = "https://${module.storage_account.fqdn["blob"]}/"
}

output "tfstate_container_name" {
  description = "The name of the Terraform state container."
  value       = var.tfstate_container_name
}
