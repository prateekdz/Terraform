# Project 07: Isolated dev, staging, and prod roots

## Objective

Use three independent Terraform root configurations with a shared encrypted
S3 module. Each root has its own working directory and therefore its own local
state in this teaching example. Production should use a protected remote
backend and separate accounts/permissions, not merely a different workspace.

## Architecture

```mermaid
flowchart LR
  Dev["environments/dev state"] --> Mod["modules/encrypted_bucket"]
  Stage["environments/staging state"] --> Mod
  Prod["environments/prod state"] --> Mod
  Mod --> Buckets["Separate versioned, encrypted, private S3 buckets"]
```

Each environment folder contains an AWS provider, region and suffix inputs,
module call, and output. `modules/encrypted_bucket` creates a uniquely prefixed
bucket with encryption, versioning, and public-access blocking. Separate
directories intentionally separate state files but do not by themselves
provide production-grade state protection.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`; AWS provider `~> 6.0`.
- AWS account and permission to create S3 buckets and bucket settings.
- Use separate AWS accounts/roles for environments where available.

## Deploy one environment

For each environment, change to its own root directory. Example for dev:

```powershell
Set-Location 13-real-world-projects/project-07-multi-environment/environments/dev
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
terraform apply
terraform output
```

Repeat with `environments/staging` and `environments/prod` as separate roots.
Always review the plan before applying. Use distinct named profiles or workload
roles; verify `aws sts get-caller-identity` and region before each environment.
No cloud apply was performed during authoring.

## Security and cost

Each bucket blocks public access, enables server-side encryption, and enables
versioning. Apply production-specific bucket policies, logging, KMS, remote
state, backups, and monitoring as required. Keep local state private; do not
commit `.terraform`, `terraform.tfstate`, or `.tfvars`. S3 storage and requests
can incur charges; version history increases storage use.

## Cleanup

From the exact root to remove:

```powershell
terraform plan -destroy
terraform destroy
```

Inspect and empty object versions before bucket removal if needed. Destroy dev
and staging only when disposable; production deletion should use a reviewed
change window and data-retention procedure.

## Troubleshooting

- **Wrong environment targeted:** check the current directory, AWS identity,
  region, state path, and bucket name before planning.
- **Module not found:** run init from the environment root; the module source is
  relative to that root.
- **Bucket name conflict:** change `project_suffix`; bucket names are globally
  unique.
- **States accidentally shared:** keep each environment root and backend key
  separate; do not copy `.terraform` or state directories between roots.
