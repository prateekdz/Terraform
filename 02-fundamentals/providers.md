# Providers

A provider is a plugin through which Terraform manages resources and reads data from an API. Providers have their own schemas, versioning, credentials, and lifecycle behavior. A provider may represent a cloud platform, SaaS service, network system, or local utility.

## Declare and configure

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}
```

The source address identifies the provider namespace and type; the constraint selects compatible releases. `terraform init` installs a selected version and records checksums in `.terraform.lock.hcl`. Commit that lock file for consistent provider selection. A constraint is not the selected version; inspect the lock file and provider documentation before upgrades.

Prefer credentials supplied by the provider's supported environment, workload identity, or shared credential chain. Do not hard-code access keys in `.tf` files or commit secret values. Provider configuration may be inherited by child modules; modules should normally declare their provider requirements and let the root configure provider instances.

## Aliases and modules

Provider aliases support multiple configurations of the same provider:

```hcl
provider "aws" {
  alias  = "secondary"
  region = var.secondary_region
}
```

A child module can receive an aliased configuration through the `providers` argument on its `module` block. Be explicit when a module needs a non-default configuration; do not assume alias names automatically flow into all modules.

## Best practices and pitfalls

- Pin a bounded, reviewed version range; upgrade deliberately and inspect provider release notes.
- Declare every provider used by a module in its `required_providers`.
- Keep credentials out of configuration and source control.
- Provider schemas determine whether changes update in place or force replacement; check the current provider docs.
- Avoid having multiple states or tools unintentionally manage the same remote object.

Official reference: [Providers](https://developer.hashicorp.com/terraform/language/providers). Continue with [resources](resources.md) and [data sources](data-sources.md).
