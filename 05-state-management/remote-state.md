# Remote state and backends

A backend determines where Terraform CLI stores state and whether it can lock operations. For shared infrastructure, select a backend with durable storage, access controls, encryption, recovery mechanisms, and locking appropriate to the team. A backend stores one state per configured key/workspace; use separate state boundaries for independently operated systems.

## S3 backend with native locking

Terraform CLI 1.17.3 supports S3 state locking using a lock file. Configure locking explicitly:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/app/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

The execution identity needs narrowly scoped access to the state object and its `.tflock` object (including the required read/write/delete operations). Limit access to the bucket/prefix, enable S3 Block Public Access, enforce TLS and encryption in bucket policy, and use SSE-KMS when key-policy and audit controls require it. Enable bucket versioning for recovery, while recognizing that retained versions also retain secrets. Protect and monitor the KMS key and bucket policies. Backend credentials should come from the AWS credential chain or a supported role assumption mechanism, never hard-coded in HCL.

## Legacy DynamoDB locking migration

`dynamodb_table` locking is a legacy S3 backend option and is deprecated for new configurations; prefer `use_lockfile = true`. The S3 backend supports configuring both mechanisms during a staged migration. Add `use_lockfile = true` while retaining `dynamodb_table`, reinitialize every runner with the same configuration, and keep both mechanisms active while old clients may still run. Once all clients use native lockfiles, stop writers, verify there are no active locks, remove the DynamoDB setting in a coordinated change, then validate the new lock path with a controlled operation. Retire the table only after this succeeds. Never force-unlock a lock unless its owner is confirmed inactive.

## Backend versus HCP Terraform

Terraform CLI backends store CLI-managed state. HCP Terraform and Terraform Enterprise offer a remote execution/workspace platform with policy, run, and team workflows; they are more than a generic state bucket. `cloud` integration is configured differently from a CLI backend. Choose and document one execution model, and do not assume local CLI behavior or backend features map one-to-one to hosted workspaces.

**Pitfalls:** backend blocks cannot interpolate variables; use partial configuration and keep credentials out of `-backend-config` files committed to Git. `terraform_remote_state` readers need access to the entire underlying state object, not just selected outputs; publish cross-stack contracts through a narrower mechanism when state confidentiality matters.

**References:** [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3), [Backend configuration](https://developer.hashicorp.com/terraform/language/backend), [HCP Terraform](https://developer.hashicorp.com/terraform/cloud-docs), [Remote state data source](https://developer.hashicorp.com/terraform/language/state/remote-state-data).
