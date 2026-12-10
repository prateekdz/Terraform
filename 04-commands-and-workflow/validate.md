# `terraform validate`

`terraform validate` checks Terraform configuration for syntactic validity and internal consistency, including resource and argument references against installed provider schemas.

```shell
terraform init
terraform validate
```

Initialization is generally required first so Terraform has provider schemas and module sources. In CI, a typical sequence is `terraform init -backend=false` followed by `terraform validate` when remote backend access is intentionally unnecessary. Choose the initialization mode that matches the configuration.

`validate` does not contact remote services to prove that resources can be created, credentials work, quotas are available, or a proposed change is safe. It is not a replacement for `terraform plan`. It also does not validate runtime behavior of provisioned systems.

## Helpful options

- `-json` emits machine-readable diagnostics for automation.
- `-no-color` removes terminal color codes.

Address each error at its source, then format and validate again. Do not silence a provider-schema mismatch by deleting lock files or selecting arbitrary provider versions.

Official reference: [validate command](https://developer.hashicorp.com/terraform/cli/commands/validate). See [fmt](fmt.md) and [plan](plan.md).
