# Examples

This directory contains examples demonstrating how to use this module.

## Available Examples

| Example | Description |
|---------|-------------|
| [default](./default/) | Deploys with default settings (CMK disabled, ZRS, soft delete enabled) |
| [cmk](./cmk/) | Deploys with Customer Managed Key (CMK) encryption enabled |

## Usage

Each example is self-contained and can be deployed independently:

```bash
cd examples/<example_name>
terraform init
terraform plan
terraform apply
```

## Notes

- Examples use random suffixes to ensure unique resource names and idempotent deployments.
- No input variables are required — all examples use sensible defaults.
- Copy `terraform.tfvars.sample` to `terraform.tfvars` to override defaults for your environment.
- Run `make fmt && make docs` from the repo root to regenerate documentation after changes.
- Add a `.e2eignore` file to an example directory to exclude it from end-to-end pipeline tests.

