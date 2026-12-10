# Terraform Commands Cheat Sheet

> Version baseline: Terraform CLI **1.17.3**, checked 2026-12-10. Command availability and behavior can change; verify `terraform -help`.

## Initialization and formatting

| Command | Purpose |
|---|---|
| `terraform version` | Print CLI/provider selection context. |
| `terraform init` | Initialize backend, providers, modules, and `.terraform`. |
| `terraform init -upgrade` | Upgrade provider/module selections within configured constraints. |
| `terraform init -reconfigure` | Reconfigure backend settings without copying prior state settings. |
| `terraform fmt` | Format HCL under the working directory recursively by default from that directory. |
| `terraform fmt -check -recursive` | CI-friendly formatting check. |
| `terraform validate` | Validate initialized configuration. |

## Review and deployment

| Command | Purpose |
|---|---|
| `terraform plan` | Create and display a plan. |
| `terraform plan -out=plan.tfplan` | Save a plan for later review/application. |
| `terraform plan -refresh-only` | Update state from providers without changing configuration-driven objects. |
| `terraform plan -destroy` | Preview destruction. |
| `terraform apply` | Interactively create a plan and ask for approval. |
| `terraform apply plan.tfplan` | Apply the saved plan; do not create or edit the plan afterward. |
| `terraform apply -replace='aws_instance.app["blue"]'` | Force replacement of one address after review. |
| `terraform apply -target=ADDRESS` | Target only for recovery/refactoring. It is not a normal dependency-complete deployment control. |
| `terraform destroy` | Interactively preview and destroy managed objects. |

## State and recovery

| Command | Purpose |
|---|---|
| `terraform output` | Display root outputs. |
| `terraform output -json` | Produce JSON for automation. |
| `terraform state list` | List resources in state. |
| `terraform state show ADDRESS` | Show provider state for one address. |
| `terraform state mv FROM TO` | Move an address in state; prefer `moved` blocks for repeatable refactors. |
| `terraform state rm ADDRESS` | Stop managing an object. It does not delete the object. |
| `terraform state pull > backup.tfstate` | Back up raw state locally; protect this file because it may contain secrets. |
| `terraform import ADDRESS ID` | Associate an existing object. Import alone does not converge all arguments. |

## Inspection and debugging

| Command | Purpose |
|---|---|
| `terraform console` | Evaluate expressions interactively. |
| `terraform graph` | Produce dependency graph DOT; use a graph renderer to visualize it. |
| `terraform providers` | Show provider requirements and selections. |
| `terraform providers lock` | Update lock entries; also see `terraform providers lock -help`. |
| `terraform show plan.tfplan` | Display a saved plan. |
| `terraform show -json plan.tfplan` | Machine-readable plan representation. |
| `terraform -help` / `terraform COMMAND -help` | Verify exact flags for the installed CLI. |

Set `TF_LOG=TRACE` only for controlled debugging and redact secrets: provider logs can expose credentials or full state values. Never commit `.tfplan`, raw state, or logs containing secrets.

Official references:
- [Terraform CLI](https://developer.hashicorp.com/terraform/cli)
- [CLI commands](https://developer.hashicorp.com/terraform/cli/commands)
- [State](https://developer.hashicorp.com/terraform/language/state)
