# Taint and Replacement

Terraform may replace a resource when a provider marks a changed argument as replacement-only, when the object is missing, or when an operator explicitly requests replacement. A replacement can involve downtime or data loss; inspect the plan.

## Modern workflow: `-replace`

Use `-replace=ADDRESS` to request replacement during planning:

```shell
terraform plan -replace=example_service.app
```

Review the plan, then use the normal approved apply workflow. For a saved plan, create it with the replacement request and apply that exact plan. The address must be the Terraform resource instance address, including an index or key when appropriate.

## Legacy `taint`

`terraform taint ADDRESS` marked a resource instance as tainted so a later plan would replace it. The command is deprecated; use the `-replace` planning option instead. The plan-based workflow makes the replacement visible before state is modified.

## Lifecycle behavior

`create_before_destroy` can reduce downtime when the provider supports parallel existence and naming constraints permit it. It may fail when a unique name cannot be duplicated. `prevent_destroy` can block planned destruction but is not a data-protection strategy. A replacement can still affect dependent resources or service availability.

Do not force replacement to "fix" a resource without diagnosing the actual issue. Back up important data, understand provider behavior, and use a maintenance window where necessary. Official reference: [plan options](https://developer.hashicorp.com/terraform/cli/commands/plan#replace-address) and [lifecycle meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle).
