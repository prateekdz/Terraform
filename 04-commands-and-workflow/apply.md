# `terraform apply`

`terraform apply` executes Terraform operations for a configuration. Without a saved plan, it creates a fresh plan and normally prompts for approval in an interactive terminal.

```shell
terraform apply
```

Read the plan before confirming. Verify the selected environment, workspace, account, region, and all planned replacements or deletions. The operation can create, modify, or remove real infrastructure and may incur costs or downtime. Avoid unattended `-auto-approve` unless a controlled workflow supplies equivalent policy checks and approval.

## Applying a saved plan

```shell
terraform plan -out=change.tfplan
terraform apply change.tfplan
```

The saved plan is the exact set of decisions being applied. Secure it as sensitive data, review it through an approved process, and do not apply a stale plan after its assumptions have changed. Terraform may reject a plan that is no longer applicable.

`terraform apply -refresh-only` applies a refresh-only plan: it updates state observations without applying configuration changes. Review its plan first. This is the supported modern refresh workflow; do not use the deprecated `terraform refresh` command.

## Failure handling

An apply is not an all-or-nothing transaction. Some operations may succeed before a later one fails. Re-run a plan after resolving the failure to understand the resulting state; do not assume nothing changed. Preserve logs and state backups according to policy, and avoid editing state manually.

Official reference: [apply command](https://developer.hashicorp.com/terraform/cli/commands/apply). Related: [plan](plan.md), [state](state.md).
