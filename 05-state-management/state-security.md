# State security

Terraform state can contain complete values returned by providers, including credentials, private endpoints, and data marked sensitive. Treat state, state backups, saved plans, crash logs, and outputs as confidential artifacts. A `sensitive = true` declaration affects display; it is not encryption or access control.

## Backend protection

For an S3 backend, use a private bucket with Block Public Access, least-privilege IAM scoped to the required state and lock objects, TLS-only access, encryption at rest, and audit logging appropriate to the environment. `encrypt = true` requests server-side encryption; configure SSE-KMS and its key policy when a customer-managed key and granular key controls are required. Deny unintended public/cross-account access and monitor policy changes. Keep bucket versioning and lifecycle retention aligned with recovery needs, because old versions preserve old secrets.

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/core/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

This backend configuration is not the security policy itself: validate bucket, KMS, and IAM controls independently. Use short-lived role credentials from the AWS credential chain. Do not commit access keys, secret backend arguments, or sensitive `-backend-config` files.

## Reduce exposure

Avoid putting long-lived secrets in Terraform-managed arguments when the provider offers a safer secret reference or write-only interface. Mark sensitive variables and outputs to reduce accidental CLI display, but assume values still exist in state and plan files. Restrict CI artifact retention, logs, workspace access, and state-download permissions. `terraform_remote_state` exposes the full underlying state to its reader identity even though configuration selects only output values; publish narrow values through a purpose-built store where appropriate.

## CLI and hosted platform distinction

Terraform CLI backends inherit security from the configured storage and identity system. HCP Terraform and Terraform Enterprise add platform controls and team/workspace permissions but still require careful access design and secret handling. Do not equate state encryption at rest with least-privilege access, nor assume hosted execution removes sensitive values from plans or state.

**Pitfalls:** deleting a state file or old S3 version does not guarantee every replica, log, or backup is erased. Document retention and incident-response procedures.

**References:** [Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data), [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3), [Input variables](https://developer.hashicorp.com/terraform/language/values/variables), [HCP Terraform security](https://developer.hashicorp.com/terraform/cloud-docs).
