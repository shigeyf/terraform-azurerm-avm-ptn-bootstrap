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

# This is the module call
# Deploys with default settings (CMK disabled, ZRS replication, soft delete enabled)
module "bootstrap" {
  source = "../../"

  customer_managed_key_name = "cmk-storage"
  key_vault_name            = "kv-bootstrap-${local.suffix}"
  location                  = "japaneast"
  resource_group_name       = "rg-bootstrap-${local.suffix}"
  storage_account_name      = "stbootstrap${local.suffix}"
  enable_telemetry          = var.enable_telemetry
  tags = {
    example = "default"
  }
}
