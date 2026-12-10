# Project 05: S3 remote state and native locking

## Objective

Bootstrap a protected S3 bucket using local state, then configure the example
root to store state remotely using S3 versioning and Terraform's native S3
lockfile (`use_lockfile = true`). The bucket must exist before remote-backend
initialization.

## Architecture

```mermaid
flowchart LR
  Bootstrap["bootstrap/ local Terraform state"] --> Bucket["Versioned encrypted S3 state bucket"]
  Root["Example root configuration"] -->|state object + .tflock| Bucket
  Root --> AppBucket["Separate example managed bucket"]
```

`bootstrap/` creates the state bucket and outputs its name. Root `versions.tf`
declares `backend "s3" {}`; `backend.hcl` provides bucket/key/region, encryption,
and native lockfile settings. `main.tf` creates a separate example S3 bucket.
Use separate state and credentials for the backend bootstrap and application
root.

## Prerequisites and bootstrap

Use Terraform `>= 1.10.0, < 2.0.0`, AWS provider `~> 6.0`, and scoped AWS
credentials. Run from this project directory.

First create the backend bucket with local state:

```powershell
Copy-Item bootstrap/terraform.tfvars.example bootstrap/terraform.tfvars
Set-Location bootstrap
terraform init
terraform validate
terraform plan
terraform apply
terraform output
Set-Location ..
```

Configure `backend.hcl` with the bucket name output by bootstrap. Keep that
configuration free of credentials. Then initialize the application root:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform init -backend-config=backend.hcl
terraform validate
terraform plan
```

Review the plan; it should use the remote backend. Apply deliberately and
verify that state is written remotely:

```powershell
terraform apply
terraform state list
terraform output
```

Native S3 locking requires access to the `.tflock` object. DynamoDB locking is
deprecated for new S3 backend configurations; do not add a DynamoDB table here.

## Security and cost

The bootstrap bucket enables versioning, server-side encryption, and S3 public
access blocking. In a real organization, additionally enforce TLS, restrict
bucket access to specific roles/prefixes, use KMS if required, alert on policy
changes, and test state-version recovery. Terraform state can contain secrets.
Protect all state versions and lockfiles. Do not commit `terraform.tfstate`,
`.terraform/`, or any credential files.

S3 storage/request charges are usually modest but persist while state exists.
Deleting the backend bucket removes recovery versions; do not destroy it until
all dependent states have been migrated/backed up and are no longer in use.

## Cleanup (only for a disposable exercise)

Destroy the root-managed example bucket while the backend still exists:

```powershell
terraform plan -destroy
terraform destroy
```

Then reconfigure the root away from S3 before removing its backend. Keep the
backend bucket if any state depends on it. For a disposable lab, after backing
up required state, destroy resources under `bootstrap/` separately:

```powershell
Set-Location bootstrap
terraform plan -destroy
terraform destroy
```

Empty all object versions and delete the bucket only after confirming no root
state or team still uses it.

## Troubleshooting

- **Backend bucket not found:** bootstrap first and verify `backend.hcl` name
  and region.
- **Lock access denied:** grant scoped read/write/delete permissions on the
  `.tflock` object and state object; do not disable locking.
- **Backend configuration changed:** use `terraform init -reconfigure` only to
  intentionally select a backend; use `-migrate-state` when migrating existing
  state and review all prompts.
- **State appears local:** verify that `terraform init -backend-config=...`
  completed successfully and that the configured key/account are correct.
- **Cannot delete bucket:** inspect object versions and confirm no state
  consumer remains.
