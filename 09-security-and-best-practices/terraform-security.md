# Terraform security

Terraform security covers source review, provider/module trust, state, credentials, plan confidentiality, CI isolation, locking, logging, and approval before apply.

## Secure project defaults

```hcl
terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "approved-account-tf-state"
    key          = "prod/app/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}
```

Use an account-specific backend configuration and approved bucket/KMS policy. Commit `.terraform.lock.hcl`; review provider checksum changes. Do not commit `.terraform/`, state, plan output, `.tfvars` containing secrets, or provider credentials.

## State

State contains resource identifiers and provider values and may contain secrets. Add private bucket controls, encryption, versioning, access logging or CloudTrail, locking, MFA/delete protection where appropriate, and retention. Limit state read to people/roles that genuinely need it. A secret marked Terraform-sensitive is still present in state.

## Plans and apply

- Run format, validation, tests, policy, and plan in CI.
- Use a protected deployment identity.
- Require plan review and account/region/resource summary.
- Apply the exact plan file rather than an independently generated plan.
- Protect plan JSON and state with short artifact retention.
- Do not run `apply -auto-approve` in production.
- Set deployment concurrency one per state to avoid overlapping writes.

## Supply chain

Pin providers and modules, verify lock-file/provider hashes, avoid unreviewed external modules, review provider/module upgrade diffs, and use private registries or signed artifacts where required. Pin Git-based modules to immutable commits/tags and document provenance.

## IAM

Terraform deployment roles need permissions to provision resources and often `iam:PassRole` for service role attachment. Permission to pass a role is not permission for the role’s actions. Scope both trust and passrole to exact service principals and role ARNs.

Never use `Action = "*"` and `Resource = "*"` as a convenient Terraform deployment policy. It is an unsafe anti-pattern. Prefer an environment-specific policy that adds resources incrementally and uses AWS policy boundaries.

**Cost and cleanup:** CI, remote state, KMS, logs, and AWS resources are potentially billable. Retain only required artifacts; delete test state artifacts, secrets, plans, runners, logs, and billable test infrastructure after review.

**References:** [Terraform recommended practices](https://developer.hashicorp.com/terraform/cloud-docs/recommended-practices), [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3), [Provider lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock), [Sensitive state](https://developer.hashicorp.com/terraform/language/state/sensitive-data).
