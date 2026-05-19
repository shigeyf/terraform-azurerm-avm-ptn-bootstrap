# main.storage.protection.tf

# Blob service data protection configuration
# - Soft delete for blobs and containers
# - Versioning for point-in-time recovery
#
# Note: AVM Storage module v0.7.0 does not expose blob service properties directly.
# Using azapi_update_resource to configure these settings.

locals {
  # Determine if any blob service properties need to be configured
  storage_protection_enabled = (
    var.storage_blob_soft_delete_retention_days > 0 ||
    var.storage_container_soft_delete_retention_days > 0 ||
    var.storage_versioning_enabled
  )
}

resource "azapi_update_resource" "storage_blob_service" {
  count = local.storage_protection_enabled ? 1 : 0

  resource_id = "${module.storage_account.resource_id}/blobServices/default"
  type        = "Microsoft.Storage/storageAccounts/blobServices@2023-05-01"
  body = {
    properties = {
      # Blob soft delete - enables recovery of deleted blobs
      deleteRetentionPolicy = {
        enabled = var.storage_blob_soft_delete_retention_days > 0
        days    = var.storage_blob_soft_delete_retention_days > 0 ? var.storage_blob_soft_delete_retention_days : null
      }

      # Container soft delete - enables recovery of deleted containers
      containerDeleteRetentionPolicy = {
        enabled = var.storage_container_soft_delete_retention_days > 0
        days    = var.storage_container_soft_delete_retention_days > 0 ? var.storage_container_soft_delete_retention_days : null
      }

      # Versioning - automatically creates a new version when a blob is modified or deleted
      isVersioningEnabled = var.storage_versioning_enabled
    }
  }
  read_headers   = var.enable_telemetry ? { "User-Agent" : local.avm_azapi_header } : null
  update_headers = var.enable_telemetry ? { "User-Agent" : local.avm_azapi_header } : null

  depends_on = [module.storage_account]
}
