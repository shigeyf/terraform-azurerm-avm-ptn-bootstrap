# _locals.tf

locals {
  # Enable purge protection on Key Vault when:
  # - Explicitly enabled via variable
  # - CMK is enabled (enable_cmk = true) - key deletion would cause data loss
  keyvault_purge_protection_enabled = var.keyvault_purge_protection_enabled || var.enable_cmk
}
