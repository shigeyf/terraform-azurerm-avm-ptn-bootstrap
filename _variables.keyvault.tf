# _variables.keyvault.tf
# Key Vault resource settings

# variable "keyvault_enable_rbac_authorization" {
#   description = "Enable RBAC authorization"
#   type        = bool
#   default     = true
# }

# -----------------------------------------------------------------------------
# Key Vault Role Assignments
# -----------------------------------------------------------------------------
variable "key_vault_role_assignments" {
  type = map(object({
    role_definition_id_or_name       = string
    principal_id                     = string
    description                      = optional(string, null)
    skip_service_principal_aad_check = optional(bool, false)
    condition                        = optional(string, null)
    condition_version                = optional(string, null)
    principal_type                   = optional(string, null)
  }))
  default     = {}
  description = <<-DESCRIPTION
    A map of role assignments to create on the Key Vault. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.

    - `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
    - `principal_id` - The ID of the principal to assign the role to.
    - `description` - (Optional) The description of the role assignment.
    - `skip_service_principal_aad_check` - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.
    - `condition` - (Optional) The condition which will be used to scope the role assignment.
    - `condition_version` - (Optional) The version of the condition syntax. Valid values are '2.0'.
    - `principal_type` - (Optional) The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`.

    > Note: The CMK-related role assignment (Key Vault Crypto User for Storage SAMI) is managed internally when `enable_cmk = true`.

    Example:
    ```hcl
    key_vault_role_assignments = {
      secrets_reader = {
        role_definition_id_or_name = "Key Vault Secrets User"
        principal_id               = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
        principal_type             = "ServicePrincipal"
      }
    }
    ```
  DESCRIPTION
  nullable    = false
}

variable "keyvault_enabled_for_deployment" {
  type        = bool
  default     = false
  description = "Enable deployment"
}

variable "keyvault_enabled_for_disk_encryption" {
  type        = bool
  default     = false
  description = "Enable disk encryption"
}

variable "keyvault_enabled_for_template_deployment" {
  type        = bool
  default     = false
  description = "Enable template deployment"
}

variable "keyvault_purge_protection_enabled" {
  type        = bool
  default     = false
  description = "Enable purge protection on Key Vault. Once enabled, it cannot be disabled. Automatically enabled when enable_cmk = true."
}

variable "keyvault_rbac_propagation_wait_duration" {
  type        = string
  default     = "120s"
  description = <<-EOT
    Duration to wait for Key Vault RBAC role assignments to propagate before proceeding with key operations.
    RBAC propagation can take time in Azure, particularly in large environments.
    Default is 120s for reliable deployments. Increase this value if you encounter permission errors
    during deployment. Format: <number>s (e.g., "120s", "180s")
  EOT

  validation {
    condition     = can(regex("^[0-9]+s$", var.keyvault_rbac_propagation_wait_duration))
    error_message = "The wait duration must be specified in seconds with format: <number>s (e.g., '120s')."
  }
}

variable "keyvault_soft_delete_retention_days" {
  type        = number
  default     = 7
  description = "Soft delete retention days"
}
