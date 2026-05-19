# _variables.naming.tf

variable "customer_managed_key_name" {
  type        = string
  description = "Name of the CMK key to create in Key Vault (if CMK is enabled)."
}

variable "key_vault_name" {
  type        = string
  description = "Name of the Key Vault to create."
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group to create."
}

variable "storage_account_name" {
  type        = string
  description = "Name of the Storage Account to create."
}
