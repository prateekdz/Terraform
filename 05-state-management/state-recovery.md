# State recovery

State recovery restores Terraform's record of infrastructure after accidental deletion, corruption, or an interrupted operation. Recovery is high-risk because a stale or mismatched state can cause Terraform to create duplicates, forget live resources, or propose destructive changes. First stop all Terraform writers and establish which backend and workspace are affected.

Identify the exact backend configuration before choosing a recovery copy:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Keep credentials out of this block. A matching key name alone is not enough to prove a backup belongs to the affected state.

## Recovery sequence

1. Preserve evidence and identify the state key, workspace, lineage, serial, and time of the last known-good state.
2. Locate a trusted version in backend version history or a protected backup. Compare its context with current infrastructure and configuration.
3. Keep the suspect state unchanged where possible. Make a separate protected copy for inspection; state files can contain credentials and secrets.
4. Restore through the backend's documented recovery process, or use supported Terraform state commands only after confirming the state identity and destination.
5. Run `terraform state list`, inspect critical addresses, then run `terraform plan` without applying. Reconcile drift or missing bindings before allowing normal operations.

For S3, bucket versioning can help recover earlier object versions. Restoring an old object version is a backend operation and can overwrite newer state; freeze writers and confirm the precise bucket, key, workspace, and version first. Do not restore an unrelated state merely because its filename matches.

## Interrupted applies and manual repair

An interrupted apply can leave partial infrastructure changes even when state was written. Refresh and inspect actual objects before retrying. Use import or `state mv`/`state rm` only for a clear address-binding correction, and preserve a rollback path. Direct JSON editing and `terraform state push` can bypass safeguards and should be last-resort operations by an experienced operator with a verified backup.

`terraform force-unlock` addresses an abandoned lock, not state corruption; confirm its owner is no longer active first. Never run competing plans/applies during recovery.

**Pitfalls:** backups are sensitive state, not harmless archives. Limit access, encrypt storage, record provenance, and delete temporary copies securely when recovery ends. Do not apply a plan until it has been checked against the recovered state and actual infrastructure.

**References:** [State recovery](https://developer.hashicorp.com/terraform/language/state), [State push](https://developer.hashicorp.com/terraform/cli/commands/state/push), [State pull](https://developer.hashicorp.com/terraform/cli/commands/state/pull), [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3).
