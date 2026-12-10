# AWS provider

The AWS provider translates Terraform resources into AWS API calls. Pin a provider major/minor range, select one explicit region, and supply credentials through an AWS-supported credential source rather than HCL. This guide assumes Terraform CLI 1.17.3 and AWS provider 6.75.0 or a compatible release in `~> 6.0`.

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

provider "aws" {
  region = var.aws_region
}
```

Use a region such as `us-east-2`; never infer a region from a workstation. Provider configuration can also set default tags, but default tags are provider metadata and do not replace resource-specific controls or account governance.

```hcl
variable "aws_region" {
  type        = string
  default     = "us-east-2"
  description = "AWS region for this stack"

  validation {
    condition     = contains(["us-east-1", "us-east-2", "us-west-2"], var.aws_region)
    error_message = "Choose an approved learning region."
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Project   = "aws-learning"
    }
  }
}
```

## Authentication

At runtime, AWS SDK credential resolution may use environment variables, a shared credentials file, an AWS IAM Identity Center session, EC2 instance roles, ECS task roles, or EKS IRSA. In CI/CD, prefer a workload identity and a short-lived session. Do not place access keys in `.tf`, `.tfvars`, plan output, state, shell history, or source control.

Separate AWS accounts or profiles are the clearer boundary for development, staging, and production. Aliased providers are useful for an explicit second region or account:

```hcl
provider "aws" {
  alias  = "audit"
  region = "us-east-1"
}
```

Pass the alias by `provider = aws.audit` on a resource. The provider alias does not change IAM authorization or billing responsibility.

## Safe operation

- Run `terraform init -upgrade` only intentionally, then review `terraform plan` and provider deprecation information.
- Lock provider checksums in `.terraform.lock.hcl` and review lock-file changes.
- Pin module and provider sources; avoid unreviewed public modules for production.
- Verify account ID and region in plan output. Provider plans may create **billable** resources.
- Protect state: AWS credentials and provider output can be sensitive, and state may contain generated values.

**References:** [AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs), [Provider configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs#provider-configuration), [Terraform Registry API](https://registry.terraform.io/v1/providers/hashicorp/aws), [AWS credential provider chain](https://docs.aws.amazon.com/sdkref/latest/guide/standardized-credentials.html).
