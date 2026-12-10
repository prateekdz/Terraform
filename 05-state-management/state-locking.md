# State locking

State locking prevents concurrent operations from modifying the same state at once. A backend that supports locking acquires a lock for operations that can write state and releases it on completion. Locking does not prevent changes made outside Terraform and does not replace coordination around infrastructure ownership.

## S3 native lock files

For new S3 backend configurations, use Terraform's native S3 lock file:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "shared/network.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
```

Grant the Terraform identity only the S3 permissions required for the selected state key and its `.tflock` file. The lock object is coordination metadata; state data remains sensitive and must be separately protected.

S3's `dynamodb_table` option is legacy/deprecated for new setups. The backend can use DynamoDB and native lock files together during a staged transition: first add `use_lockfile = true` while retaining `dynamodb_table`, then reinitialize all runners to that configuration. Keep the table available while any old client may still use it. After every runner has migrated, freeze writers, verify neither mechanism has an active lock, remove the DynamoDB setting, and confirm a controlled operation acquires/releases the S3 lock. Only then retire the table. Never force-unlock a lock unless its owner is confirmed inactive.

## Diagnosing a stuck lock

When Terraform reports a lock, first identify the process, CI job, or user that holds it. Wait if it is active. If the operation has definitively ended but left a stale lock, `terraform force-unlock LOCK_ID` can remove it. This is intentionally hazardous: never force-unlock a lock owned by a live operation, and verify backend, workspace, and lock ID before proceeding. `-lock=false` is not a general workaround; it removes the concurrency safeguard and should be avoided for shared state.

Local state does not offer team-wide distributed locking. HCP Terraform/Enterprise has its own run and workspace coordination model; follow that platform's workflow instead of assuming S3 lock controls apply.

**Pitfalls:** an apply that is interrupted may leave a lock requiring investigation; deleting a lock record manually while its owner is still running can permit competing writes and corrupt state. Lock contention often signals overlapping automation, not a reason to disable locking.

**References:** [State locking](https://developer.hashicorp.com/terraform/language/state/locking), [Force unlock](https://developer.hashicorp.com/terraform/cli/commands/force-unlock), [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3).
