# Debugging Terraform

Debug in read-only mode first. Preserve the resource address, target, commit, Terraform/provider versions, and backend key before changing anything.

## Start checklist

```bash
terraform version
terraform workspace show
terraform state list
terraform providers
terraform validate
terraform plan -input=false -lock=true -detailed-exitcode
```

Record the exact root module and backend config:

```bash
terraform init -input=false -reconfigure
terraform show -no-color
```

Do not run destructive state or apply commands during initial diagnosis.

## Interpret exit codes

- `0`: plan succeeded with no changes.
- `1`: error.
- `2`: changes present only when `-detailed-exitcode` is used.

## Structured logs

Terraform logs support `TRACE`, `DEBUG`, `INFO`, `WARN`, and `ERROR` via `TF_LOG`. Use only for an approved troubleshooting window:

```bash
TF_LOG=INFO terraform plan -no-color
```

Redirect provider/trace logs to a protected file on an isolated runner:

```bash
TF_LOG=TRACE TF_LOG_PATH=terraform.log terraform validate
```

Logs can contain state values, credentials from provider SDK internals, resource names, and personal data. Treat the log as sensitive, expire it quickly, and redact it before sharing.

## Graph and state

```bash
terraform graph -type=plan > graph.dot
terraform state list
terraform state show 'module.network.aws_vpc.main'
```

Use a graph viewer only after ensuring resource addresses do not reveal sensitive data. `terraform state show` can print secret-bearing state values.

## Isolation

Create a disposable copy with the same provider and backend read access:

- Use a separate workspace or isolated state key.
- Do not point test code at production state.
- Use read-only credentials first.
- Freeze concurrent applies.
- Recreate a plan after the root cause is identified.

## Provider and API debugging

Enable provider logs only after Terraform-level logging has been ruled out. Compare the provider request:

1. Target identity and account.
2. Region/project/subscription.
3. Resource address.
4. Requested operation and API response.
5. Whether the API normalized or rejected the input.

Use cloud audit logs to correlate Terraform timestamps and role session IDs.

## Stop conditions

Stop debugging if:

- The target account is uncertain.
- State lock ownership is active.
- The plan contains unexpected replacements/deletes.
- Logs expose secrets.
- A provider/API operation is mutating despite the current command.

Escalate to the platform or provider-specific runbook instead of guessing.

Reference: [debugging Terraform](https://developer.hashicorp.com/terraform/internals/debugging), [Terraform graph](https://developer.hashicorp.com/terraform/cli/commands/graph).
