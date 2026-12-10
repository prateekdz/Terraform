# `terraform plan`

`terraform plan` compares configuration with Terraform state and provider observations, then shows proposed actions without applying them. Review a plan before any change to managed infrastructure.

```shell
terraform plan
```

The plan may show create, update, delete, or replacement actions. Replacement is commonly indicated as destroy then create, or create then destroy depending on lifecycle configuration. Provider behavior and remote API constraints determine whether an update is in-place.

## Saved plans

```shell
terraform plan -out=change.tfplan
terraform show change.tfplan
```

A saved plan can later be applied exactly as planned using `terraform apply change.tfplan`. Treat plan files as sensitive: they can contain input values, including secrets, and should be stored only in a protected location. Recreate a plan if relevant configuration, state, inputs, or target environment changed.

`-var` and `-var-file` supply inputs; `-refresh-only` creates a plan to update state observations without proposing configuration changes; `-destroy` plans destruction and should be used only in an explicitly authorized teardown workflow. Avoid routine use of `-target`, `-refresh=false`, and `-lock=false`; they can bypass assumptions or hide differences.

## Review checklist

Confirm workspace, account, region, resource addresses, unknown values, replacements/deletions, dependencies, security exposure, cost, backups, and service impact. A plan is a prediction, not a guarantee: external conditions can change before apply.

Official reference: [plan command](https://developer.hashicorp.com/terraform/cli/commands/plan). See [apply](apply.md) and [state](state.md).
