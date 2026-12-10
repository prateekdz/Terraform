# Terraform Workspaces

Workspaces provide multiple state instances for one configuration and backend. The default workspace is named `default`; additional workspaces have separate state data in backends that support them.

```shell
terraform workspace list
terraform workspace show
terraform workspace new staging
terraform workspace select staging
```

Workspace selection affects which state Terraform uses, so verify it before planning or applying. A workspace can be referenced in expressions as `terraform.workspace`, often to vary environment-specific values.

## What workspaces are not

Workspaces do not provide separate configuration, credentials, access controls, or cloud accounts by themselves. They are usually appropriate for similar, isolated instances of the same configuration, such as temporary test environments. For environments requiring different permissions, lifecycle, architecture, or independent ownership, separate root configurations and state may be clearer and safer.

Do not treat workspace names as security boundaries. The same backend permissions may allow access to every workspace. A wrong selection can plan against the wrong state.

Before creating or deleting a workspace, understand the backend and state ownership. Removing a workspace may remove its state record; it does not necessarily destroy remote resources. Do not delete workspaces as a cleanup shortcut. Use the organization's approved teardown and state-retention process.

Official reference: [Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces). See [state](state.md) and [plan](plan.md).
