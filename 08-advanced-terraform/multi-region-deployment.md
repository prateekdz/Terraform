# Multi-region deployment

Terraform can manage resources in multiple regions by configuring provider aliases and passing the intended provider to each resource or module. Keep region-specific state and data flows explicit; do not assume that a resource is globally available or that all regions have identical service features.

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "west"
  region = "us-west-2"
}

resource "aws_s3_bucket" "primary" {
  bucket = var.primary_bucket_name
}

resource "aws_s3_bucket" "replica" {
  provider = aws.west
  bucket   = var.replica_bucket_name
}
```

For child modules, declare `configuration_aliases` if the child needs named configurations and map them in the caller's `providers` argument. Prefer one module instance per region when that makes ownership and outputs clear; a module cannot dynamically synthesize provider configurations through `for_each`.

Design explicit cross-region replication, failover, DNS, encryption keys, and data residency behavior rather than assuming provider aliasing creates resilience. Confirm that each region supports the chosen resource arguments and provider version. Use region-specific variables and avoid embedding sensitive endpoints in outputs.

**Pitfalls:** provider aliases are configuration identities, not regions inferred from resource arguments. A default provider can accidentally create resources in the wrong region. Cross-region dependencies can increase apply coupling; separate states may be preferable when regions are operated independently.

**References:** [Provider configuration](https://developer.hashicorp.com/terraform/language/providers/configuration), [Provider aliases](https://developer.hashicorp.com/terraform/language/providers/configuration#alias-multiple-provider-configurations), [Provider configurations in modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers).
