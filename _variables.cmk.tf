# _variables.cmk.tf
# Customer Managed Key (CMK) settings for Storage Account encryption

variable "customer_managed_key_policy" {
  type = object({
    key_type   = optional(string, "RSA")
    key_size   = optional(number, 4096)
    curve_type = optional(string, null)

    # Approach 1: Periodic rotation (mutually exclusive with expiry-based)
    rotation_period = optional(string, "P90D") # Rotate every 90 days

    # Approach 2: Expiry-based rotation (set rotation_period = null to use this)
    expire_after         = optional(string, null) # e.g., "P365D" for 1 year
    rotate_before_expiry = optional(string, null) # e.g., "P30D"
    notify_before_expiry = optional(string, null) # e.g., "P45D" (should be > rotate_before_expiry)
  })
  default = {
    key_type        = "RSA"
    key_size        = 4096
    rotation_period = "P90D" # Simple: rotate every 90 days
  }
  description = <<-EOT
    Key policy for Customer Managed Key (CMK).

    - key_type: "RSA" or "EC". RSA recommended for Storage Account encryption.
    - key_size: For RSA: 2048, 3072, or 4096 (default: 4096). For EC: ignored (use curve_type).
    - curve_type: For EC only: "P-256", "P-384", "P-521", or "P-256K".

    Rotation Policy (choose ONE approach):

    1. Periodic rotation (recommended for CMK):
       - rotation_period: Rotate key every X days (e.g., "P90D" = 90 days)
       - No expiration, keys remain valid indefinitely but are rotated periodically

    2. Expiry-based rotation:
       - expire_after: Key expires X days after creation (e.g., "P365D")
       - rotate_before_expiry: Rotate Y days before expiry (e.g., "P30D")
       - notify_before_expiry: Notify Z days before expiry (Z > Y, e.g., "P45D")

    Duration format: ISO 8601 (P[n]Y[n]M[n]D - e.g., "P90D" = 90 days, "P1Y" = 1 year)
  EOT

  validation {
    condition = (
      var.customer_managed_key_policy.rotation_period != null ||
      var.customer_managed_key_policy.expire_after != null
    )
    error_message = "Either rotation_period (periodic) or expire_after (expiry-based) must be specified."
  }
  validation {
    condition = !(
      var.customer_managed_key_policy.rotation_period != null &&
      var.customer_managed_key_policy.expire_after != null
    )
    error_message = "rotation_period and expire_after are mutually exclusive. Choose one rotation approach."
  }
  validation {
    condition = (
      var.customer_managed_key_policy.expire_after == null ||
      var.customer_managed_key_policy.rotate_before_expiry != null
    )
    error_message = "When using expire_after, rotate_before_expiry must also be specified."
  }
  validation {
    condition = (
      var.customer_managed_key_policy.key_type != "RSA" ||
      contains([2048, 3072, 4096], var.customer_managed_key_policy.key_size)
    )
    error_message = "For RSA keys, key_size must be 2048, 3072, or 4096."
  }
}

variable "enable_cmk" {
  type        = bool
  default     = false
  description = <<-EOT
    Enable Customer Managed Key (CMK) for Storage Account encryption using System Assigned Managed Identity.
    When enabled, the deployer must have "Key Vault Crypto Officer" role on the Key Vault.
    Pass the deployer's role assignment via `key_vault_role_assignments` or assign it at a higher scope.
  EOT
}
