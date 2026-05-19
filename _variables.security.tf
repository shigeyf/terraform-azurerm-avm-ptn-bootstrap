# _variables.security.tf
#
# Security and protection settings for Bootstrap resources
# - Network security: Public access with IP restrictions (Deny by default)
# - Resource locks: Prevent accidental deletion or modification

variable "allowed_ip_ranges" {
  type        = list(string)
  default     = []
  description = <<-EOT
    List of public IP addresses or CIDR ranges allowed to access Bootstrap resources.
    Applied to both Storage Account and Key Vault.
    Examples: ["203.0.113.0/24", "198.51.100.10"]
  EOT

  validation {
    condition = alltrue([
      for ip in var.allowed_ip_ranges :
      can(cidrhost(ip, 0)) || can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", ip))
    ])
    error_message = "Each entry must be a valid IPv4 address or CIDR range."
  }
}

# -----------------------------------------------------------------------------
# Resource Lock
# -----------------------------------------------------------------------------
variable "lock" {
  type = object({
    kind = string
    name = optional(string, null)
  })
  default     = null
  description = <<-DESCRIPTION
    Controls the Resource Lock configuration for the bootstrap resource group. The following properties can be specified:

    - `kind` - (Required) The type of lock. Possible values are `"CanNotDelete"` and `"ReadOnly"`.
    - `name` - (Optional) The name of the lock. If not specified, the name will be auto-generated as `lock-<resource_group_name>`.

    Example (minimal - name auto-generated):
    ```hcl
    lock = {
      kind = "CanNotDelete"
    }
    # Generated name: lock-rg-lz-platform-bootstrap-prd-jpe-e4d0f3
    ```

    Example (explicit name):
    ```hcl
    lock = {
      kind = "CanNotDelete"
      name = "my-custom-lock-name"
    }
    ```
  DESCRIPTION

  validation {
    condition     = var.lock != null ? contains(["CanNotDelete", "ReadOnly"], var.lock.kind) : true
    error_message = "Lock kind must be either `\"CanNotDelete\"` or `\"ReadOnly\"`."
  }
}
