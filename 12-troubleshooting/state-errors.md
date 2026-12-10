# State Errors

## Symptom: `Error acquiring the state lock`

**Recognizable diagnostic**

```text
Error: Error acquiring the state lock
Lock Info:
  ID:
  Operation:
  Who:
  Time:
```

**Diagnostics**

- Check CI job/running process ownership.
- Confirm the backend key/workspace and environment.
- Inspect backend-native lock data.
- Verify the operator is not holding a stale shell session.

**Safe fixes**

Do not immediately run `terraform force-unlock`. First confirm no apply or state operation is active. If stale, copy the lock ID and release it through the approved runbook:

```bash
terraform force-unlock LOCK_ID
```

This command can corrupt state if used while Terraform is active. Review who/when and backend state before forcing.

**Prevention**

Use one concurrency group per backend/workspace, locking, and a reasonable `-lock-timeout=5m`.

## Symptom: `No matching State` or wrong resources

**Diagnostics**

```bash
terraform workspace list
terraform state list
terraform show
```

**Root causes**

- Wrong backend configuration or key.
- Wrong workspace/environment.
- Partial/overwritten backend config.
- State was initialized for a different root module.

**Safe fix**

Stop before apply. Confirm backend URL, key, region, account/project/subscription, and workspace against the change ticket. Reconfigure explicitly:

```bash
terraform init -reconfigure -backend-config=env/prod.backend.hcl
```

Never copy state to guess at a match. Back up and validate it in an isolated environment.

**Prevention**

Use explicit backend config, CI environment variables for target IDs, and state key naming that includes owner and environment.

## Symptom: state corruption or missing resource

**Diagnostics**

- Check backend object and version history.
- Compare `terraform state list` with the provider inventory.
- Run `terraform plan -refresh-only` in read-only credentials.
- Check provider logs and prior CI runs.

**Safe fix**

Restore from a tested backend snapshot or use `terraform state pull` to create an encrypted local backup. For state recovery, stop all writers and follow provider-specific recovery. Use `state mv`, `state rm`, or `import` only in an approved change with backup and plan.

**Prevention**

Enable state versioning, encryption, restricted write access, and independent state inventories.

Reference: [state](https://developer.hashicorp.com/terraform/language/state), [state locking](https://developer.hashicorp.com/terraform/language/state/locking), [state CLI](https://developer.hashicorp.com/terraform/cli/commands/state).
