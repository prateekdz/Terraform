# `terraform show`

`terraform show` displays a human-readable representation of a saved plan or Terraform state snapshot.

```shell
terraform show
terraform show change.tfplan
```

With no file argument, it displays the current state snapshot known to the working directory. With a saved plan, it shows planned changes. Use this to inspect what Terraform knows, not as a substitute for reviewing the full plan or provider documentation.

`-json` produces machine-readable output for tooling:

```shell
terraform show -json change.tfplan
```

JSON output can include sensitive values. Protect it like state and saved plans; do not publish it in CI logs, tickets, or source control. The `show` command is read-only and does not apply the displayed operations.

For focused root outputs, `terraform output` is more convenient. To inspect or change state bindings, use the supported `terraform state` subcommands and take a backup before state operations. See [state](state.md), [plan](plan.md), and the [show command reference](https://developer.hashicorp.com/terraform/cli/commands/show).
