# _variables.storage.tf

# -----------------------------------------------------------------------------
# Storage Account Role Assignments
# -----------------------------------------------------------------------------
variable "storage_account_role_assignments" {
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
    A map of role assignments to create on the Storage Account. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.

    - `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
    - `principal_id` - The ID of the principal to assign the role to.
    - `description` - (Optional) The description of the role assignment.
    - `skip_service_principal_aad_check` - (Optional) If set to true, skips the Azure Active Directory check for the service principal in the tenant. Defaults to false.
    - `condition` - (Optional) The condition which will be used to scope the role assignment.
    - `condition_version` - (Optional) The version of the condition syntax. Valid values are '2.0'.
    - `principal_type` - (Optional) The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`.

    > Note: The CMK-related role assignment (Key Vault Crypto User for Storage SAMI) is managed internally and cannot be overridden.

    Example:
    ```hcl
    storage_account_role_assignments = {
      ci_cd_pipeline = {
        role_definition_id_or_name = "Storage Blob Data Contributor"
        principal_id               = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
        principal_type             = "ServicePrincipal"
      }
    }
    ```
  DESCRIPTION
  nullable    = false
}

variable "storage_blob_soft_delete_retention_days" {
  type        = number
  default     = 7
  description = "Number of days to retain soft-deleted blobs. Set to 0 to disable."

  validation {
    condition     = var.storage_blob_soft_delete_retention_days >= 0 && var.storage_blob_soft_delete_retention_days <= 365
    error_message = "Blob soft delete retention days must be between 0 and 365."
  }
}

variable "storage_container_soft_delete_retention_days" {
  type        = number
  default     = 7
  description = "Number of days to retain soft-deleted containers. Set to 0 to disable."

  validation {
    condition     = var.storage_container_soft_delete_retention_days >= 0 && var.storage_container_soft_delete_retention_days <= 365
    error_message = "Container soft delete retention days must be between 0 and 365."
  }
}

variable "storage_replication_type" {
  type        = string
  default     = "ZRS" # Default to ZRS for data protection
  description = "Storage Account replication type. LRS for dev/test, ZRS or GRS for production."

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.storage_replication_type)
    error_message = "storage_replication_type must be one of: LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  }
}

variable "storage_versioning_enabled" {
  type        = bool
  default     = true
  description = "Enable blob versioning for point-in-time recovery."
}

variable "tfstate_container_name" {
  type        = string
  default     = "tfstate"
  description = "Name of the container for Terraform state files"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.tfstate_container_name)) || (length(var.tfstate_container_name) >= 3 && length(var.tfstate_container_name) <= 63 && can(regex("^[a-z0-9-]+$", var.tfstate_container_name)))
    error_message = "Container name must be 3-63 characters, lowercase letters, numbers, and hyphens only."
  }
}
