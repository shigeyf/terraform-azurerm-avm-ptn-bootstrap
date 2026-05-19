terraform {
  required_version = "~> 1.9"

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.5"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.37"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
    modtm = {
      source  = "azure/modtm"
      version = "~> 0.3"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "azurerm" {
  storage_use_azuread = true
  features {}
}

resource "random_pet" "this" {
  length    = 1
  separator = ""
}

resource "random_integer" "suffix" {
  max = 999
  min = 100
}

locals {
  suffix = "${random_pet.this.id}${random_integer.suffix.result}"
}

data "azurerm_client_config" "current" {}

# Retrieve the deployer's current public IP for firewall rules
data "http" "deployer_ip" {
  url = "https://api.ipify.org"
}

# This example enables Customer Managed Key (CMK) encryption
# with automatic key rotation every 90 days.
module "bootstrap" {
  source = "../../"

  customer_managed_key_name = "cmk-storage"
  key_vault_name            = "kv-boot-cmk-${local.suffix}"
  location                  = "japaneast"
  resource_group_name       = "rg-bootstrap-cmk-${local.suffix}"
  storage_account_name      = "stbootcmk${local.suffix}"
  # Allow deployer's IP through the firewall
  allowed_ip_ranges = [chomp(data.http.deployer_ip.response_body)]
  customer_managed_key_policy = {
    key_type        = "RSA"
    key_size        = 4096
    rotation_period = "P90D"
  }
  # Enable CMK encryption
  enable_cmk       = true
  enable_telemetry = var.enable_telemetry
  # Key Vault settings
  keyvault_soft_delete_retention_days          = 7
  storage_blob_soft_delete_retention_days      = 7
  storage_container_soft_delete_retention_days = 7
  # Grant deployer Key Vault Crypto Officer for key operations
  key_vault_role_assignments = {
    deployer_crypto_officer = {
      role_definition_id_or_name = "Key Vault Crypto Officer"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }
  # Storage data protection
  storage_replication_type   = "ZRS"
  storage_versioning_enabled = true
  tags = {
    example = "cmk"
  }
}
