# Recovery Scenarios

Recovery must preserve state, identity, audit trail, and approval. Never improvise `rm`, `state rm`, or import commands while production jobs are running.

## Scenario: failed apply halfway through

**Symptoms**

- Apply reports partial resource creation.
- State has resources the plan did not fully install.
- Re-running apply returns conflict or existing resource errors.

**Diagnostics**

1. Preserve apply logs and plan artifact.
2. Stop all writers.
3. Confirm lock release and state version.
4. Run a read-only provider inventory.
5. Run `terraform plan -refresh-only -out=recovery-plan.tfplan`.

Do not immediately destroy or re-apply from an old plan.

**Safe recovery**

- Refresh state in an isolated approved window.
- Import manually created resources only when ownership is certain.
- Correct configuration/provider drift and run a normal plan.
- Resume with a newly reviewed plan.
- Use state backup if refresh corrupted or erased actual state.

## Scenario: accidental state deletion or overwrite

**Diagnostics**

- Check backend object version history.
- Identify the last successful CI apply and state lock owner.
- Compare state snapshots and provider inventory.

**Safe recovery**

Restore the latest state version through the backend-native approved process. Take a copy of the corrupted state first if accessible:

```bash
terraform state pull > state-backup.tfstate
```

Protect the backup as it can contain secret-bearing values. Do not commit it.

If no valid state exists, inventory resources and reconstruct state through import, but verify every import owner and apply a plan before any change.

## Scenario: accidental cloud deletion

**Diagnostics**

- Check cloud audit logs and deletion protection.
- Determine whether deletion is completed or pending soft-delete.
- Identify dependent resources and DNS/identity changes.

**Safe recovery**

Stop Terraform until scope is known. Restore only if provider/cloud backup and policy allow:

- Use provider-native point-in-time restoration or soft-delete recovery.
- Import restored resources into a known state.
- Recreate stateless resources from configuration.
- Re-run a normal plan only after state and reality match.

Do not run `terraform destroy` to “clean up” a partial deletion.

## Scenario: wrong account/subscription/project apply

**Diagnostics**

- Record provider target IDs and apply identity.
- Check audit logs and list changed resources.
- Freeze further pipeline runs.

**Safe recovery**

- Notify environment owners and isolate credentials.
- Revoke or disable the apply identity/session if misuse is suspected.
- Compare state to cloud inventory.
- Restore or import only through the environment owner.
- Rotate secrets only if they may have been exposed.
- Run a full audit of the wrong target.

Do not assume deleting wrong-cloud resources is safe; they may be separately owned.

## Scenario: Terraform module or provider upgrade failure

**Diagnostics**

- Compare lock file and module version diff.
- Reproduce plan in staging with production-shaped state.
- Check provider migration and deprecated attributes.

**Safe recovery**

Restore the lock/module versions, clear only `.terraform/`, and reinitialize. Re-run a no-change plan against a backed-up state copy before applying. Migrate state or providers only in an explicit change window.

## Recovery controls

- Remote state versioning and tested restore.
- Separate immutable backups for account/provider failures.
- Two-person approval for force unlock, state restore, import, or `removed` operations.
- Break-glass identity that is excluded from normal CI and logged.
- Runbook references for each cloud, region/account, and backend.
- Post-recovery validation and a read-only plan.

Reference: [state recovery](https://developer.hashicorp.com/terraform/language/state), [state backup](https://developer.hashicorp.com/terraform/language/state/backup), [CLI import](https://developer.hashicorp.com/terraform/cli/import).
