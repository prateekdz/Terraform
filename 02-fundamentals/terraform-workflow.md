# Terraform Workflow

Terraform's normal workflow separates configuration, planning, and execution so proposed changes can be reviewed before they affect infrastructure.

## Standard sequence

```shell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

- `init` configures the backend and installs providers/modules. Re-run it when dependency or backend settings change.
- `fmt` formats Terraform files consistently.
- `validate` checks syntax and internal consistency; it does not prove that credentials, remote APIs, quotas, or runtime behavior are correct.
- `plan` compares configuration with state and observed objects, then presents proposed actions.
- `apply` executes a plan. In an interactive terminal it ordinarily asks for confirmation when no saved plan is supplied.

Review the plan in context: confirm account/project, region, workspace, resource addresses, replacements, deletions, permissions, and cost implications. For controlled automation, create a saved plan (`terraform plan -out=change.tfplan`), review and securely handle it, then apply that exact plan with `terraform apply change.tfplan`. A plan file can contain sensitive values; protect it and remove it according to your organization's retention policy.

## State and collaboration

Use a remote backend with supported locking for shared state. Locking reduces conflicting state operations but is not a substitute for coordinating infrastructure changes. Restrict state and plan-file access. Do not commit state, secret variable files, or plans to source control.

Terraform is not a continuous background reconciler. Run plans regularly or through a controlled pipeline to detect drift. Out-of-band changes may appear as proposed corrections. Refresh-only plans and applies can update state observations without applying configuration changes; see [state](../04-commands-and-workflow/state.md).

## Common errors

- Applying from the wrong root directory, workspace, account, or region.
- Treating `validate` as a remote connectivity test.
- Approving a plan after configuration or state has changed.
- Running concurrent operations against shared state without coordination.
- Using `-auto-approve` without an equivalent approval control.

See [init](../04-commands-and-workflow/init.md), [plan](../04-commands-and-workflow/plan.md), and [apply](../04-commands-and-workflow/apply.md).
