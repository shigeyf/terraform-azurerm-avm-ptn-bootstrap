# CMK-enabled example

This deploys the module with Customer Managed Key (CMK) encryption enabled:

- CMK enabled with RSA-4096 key and 90-day auto-rotation
- ZRS replication for zone redundancy
- Soft delete enabled (7 days retention)
- Blob versioning enabled
- IP restriction example included

## Prerequisites

The Key Vault uses RBAC authorization. The deployer (user or service principal running
`terraform apply`) must have **Key Vault Crypto Officer** role on the Key Vault to
create and manage keys.

This example grants the role via `key_vault_role_assignments`. If running in a CI/CD
pipeline where the service principal already has this role at a higher scope, you can
omit the `key_vault_role_assignments` block.
