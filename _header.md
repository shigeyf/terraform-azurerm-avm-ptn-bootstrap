# Bootstrap Module

This module deploys the foundational infrastructure (Layer 0) for the DevOps Landing Zone. It creates the state backend and secret store that all other layers depend on.

## Overview

The Bootstrap module provisions:

- **Resource Group** - Container for all bootstrap resources
- **Storage Account** - Terraform state backend with optional CMK encryption
- **Key Vault** - Secrets management with RBAC authorization
- **Customer Managed Key** (optional) - For Storage Account encryption

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│  Bootstrap Module (Layer 0)                                         │
│                                                                     │
│  ┌──────────────────┐                                               │
│  │ Resource Group   │  Lifecycle anchor for all resources          │
│  └────────┬─────────┘                                               │
│           │                                                         │
│  ┌────────▼─────────────────────────────────────────────────────┐   │
│  │ Key Vault (AVM Module)                                       │   │
│  │  • RBAC authorization enabled                                │   │
│  │  • Purge protection (production)                             │   │
│  └────────┬─────────────────────────────────────────────────────┘   │
│           │                                                         │
│  ┌────────▼─────────────────────────────────────────────────────┐   │
│  │ Storage Account (AVM Module)                                 │   │
│  │  • Terraform state container                                 │   │
│  │  • Optional CMK encryption                                   │   │
│  │  • Blob versioning & soft delete                             │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

## Usage

### Basic Usage

```hcl
module "bootstrap" {
  source  = "Azure/avm-ptn-bootstrap/azurerm"
  version = "~> 0.1"

  location                  = "japaneast"
  resource_group_name       = "rg-platform-bootstrap"
  storage_account_name      = "stplatformbootstrap"
  key_vault_name            = "kv-platform-bootstrap"
  customer_managed_key_name = "cmk-storage"

  tags = {
    project = "platform-landing-zone"
    purpose = "terraform-state"
  }
}
```

### With CMK Encryption

> **Prerequisites**: When `enable_cmk = true`, the Key Vault uses RBAC authorization.
> The deployer (user or service principal running `terraform apply`) must have
> **Key Vault Crypto Officer** role on the Key Vault to create and manage keys.
> Pass the deployer's role assignment via `key_vault_role_assignments`, or ensure
> the role is already assigned at a higher scope (e.g., subscription or resource group).

```hcl
data "azurerm_client_config" "current" {}

module "bootstrap" {
  source  = "Azure/avm-ptn-bootstrap/azurerm"
  version = "~> 0.1"

  location                  = "japaneast"
  resource_group_name       = "rg-platform-bootstrap"
  storage_account_name      = "stplatformbootstrap"
  key_vault_name            = "kv-platform-bootstrap"
  customer_managed_key_name = "cmk-storage"
  enable_cmk                = true

  key_vault_role_assignments = {
    deployer_crypto_officer = {
      role_definition_id_or_name = "Key Vault Crypto Officer"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }

  tags = {
    project = "platform-landing-zone"
    purpose = "terraform-state"
  }
}
```

### With Resource Lock

```hcl
module "bootstrap" {
  source  = "Azure/avm-ptn-bootstrap/azurerm"
  version = "~> 0.1"

  location                  = "japaneast"
  resource_group_name       = "rg-platform-bootstrap"
  storage_account_name      = "stplatformbootstrap"
  key_vault_name            = "kv-platform-bootstrap"
  customer_managed_key_name = "cmk-storage"

  lock = {
    kind = "CanNotDelete"
  }

  tags = {
    project = "platform-landing-zone"
    purpose = "terraform-state"
  }
}
```

## Design Decisions

| AVM Interface | Status | Rationale |
|---------------|--------|-----------|
| `managed_identities` | N/A | System Assigned MI is managed internally for Storage Account CMK |
| `diagnostic_settings` | N/A | Log Analytics is configured in Layer 1 |
| `private_endpoints` | N/A | VNet/Subnet is configured in Layer 1 |

