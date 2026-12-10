# Terraform CLI Reference

This page summarizes common Terraform CLI commands for Terraform **1.17.3** (checked 2026-12-10). Consult each command's official reference for the complete options and current behavior.

## Everyday commands

| Command | Purpose |
|---|---|
| `terraform init` | Configure backend and install providers/modules |
| `terraform fmt` | Format Terraform source |
| `terraform validate` | Check configuration syntax and consistency |
| `terraform plan` | Preview proposed operations |
| `terraform apply` | Execute an approved plan |
| `terraform show` | Display plan or state details |
| `terraform output` | Display root-module outputs |
| `terraform console` | Evaluate expressions interactively |

## State and environment commands

- `terraform state list|show|mv|rm|pull` inspect or manage state bindings. Treat state and its output as sensitive; back up before changes.
- `terraform import` is an imperative import workflow; prefer declarative `import` blocks where practical.
- `terraform workspace list|show|new|select|delete` manages separate state instances within a backend. Verify the active workspace before every plan.
- `terraform providers` shows provider requirements and their sources.
- `terraform version` displays CLI version.

## Options requiring special care

- `-auto-approve` skips the interactive approval prompt. Use only with an equivalent controlled approval process.
- `-target` narrows operations and is intended for exceptional recovery scenarios, not normal workflows.
- `-lock=false` disables state locking where supported and can permit conflicting operations.
- `-refresh=false` skips observation refresh and may produce stale plans.
- `-replace=ADDRESS` requests replacement in a plan; review its effects.
- `-refresh-only` plans/applies state-observation updates. This is the modern alternative to the deprecated `terraform refresh` workflow.
- `-destroy` plans or applies destruction and is potentially irreversible.

Legacy notes: `terraform taint` is deprecated in favor of `terraform plan -replace=ADDRESS`; the standalone `terraform refresh` command is deprecated in favor of plan/apply with `-refresh-only`. Do not use deprecated workflows in new runbooks.

Never put credentials directly in command-line arguments, where they may be recorded in shell history or process listings. Use secure provider credential mechanisms. Official [CLI documentation](https://developer.hashicorp.com/terraform/cli) and [command index](https://developer.hashicorp.com/terraform/cli/commands).
