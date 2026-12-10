# Terraform Providers Reference

Providers translate Terraform resources and data sources into API operations. Selection is declared in `required_providers`; provider configuration supplies endpoint/account/region context.

## Constraint syntax

```hcl
terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

Constraint notes:
- `~> 6.0` permits compatible 6.x releases under Terraform's pessimistic-constraint rules.
- Major upgrades can include breaking resource schema or behavior changes.
- Commit a lock file for reproducibility, but review lock upgrades.
- Pin module/provider versions for production and test upgrades.

## Provider aliases

```hcl
provider "aws" {
  alias  = "audit"
  region = "us-east-1"
}

resource "aws_s3_bucket" "audit" {
  provider      = aws.audit
  bucket_prefix = "audit-logs-"
}
```

Pass aliases explicitly into modules with `providers = { aws = aws.audit }`.

## Authentication cautions

- Prefer workload identity, environment credentials, or short-lived assumed roles.
- Do not hard-code access keys in HCL or tfvars.
- Redact debug logs and plan artifacts.
- Verify account, tenant, subscription/project, region, and plan ownership before apply.
- Cloud apply may incur charges or create billable resources.

## Registry and official links

- [Providers overview](https://developer.hashicorp.com/terraform/language/providers)
- [Provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)
- [Terraform Registry](https://registry.terraform.io/)
- [AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AzureRM provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
