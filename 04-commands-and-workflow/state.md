# Terraform State

Terraform state records bindings between configuration addresses and remote objects, along with attributes and metadata needed to plan future changes. It is essential operational data, not a cache to delete when a plan looks unexpected.

## Protect state

State may contain secrets even when variables or outputs are marked sensitive. Restrict read access, encrypt storage and transport, enable backend locking where supported, and maintain tested backups/version history. Prefer a remote backend for shared teams. Never commit state or publish it in logs.

## Inspect and manage

Common read or carefully controlled subcommands include:

```shell
terraform state list
terraform state show ADDRESS
terraform state pull
```

`state pull` writes raw state to standard output, so its output is sensitive. `state mv`, `state rm`, `state push`, and similar operations alter Terraform's state model and require a backup and clear migration plan. Removing a binding does not delete the remote object; the next plan may propose a new object. Do not edit the JSON state by hand.

State locking coordinates state-changing operations but does not prevent out-of-band changes or make infrastructure actions transactional.

## Refresh and drift

Terraform refreshes observations during planning by default. To update state observations without applying configuration changes, review and use a `terraform plan -refresh-only` followed, if approved, by `terraform apply -refresh-only`. The older `terraform refresh` workflow is deprecated; do not recommend or use it. A refresh-only apply can change state and affect later plans, so review what changed.

Use import blocks or `terraform import` to establish ownership of existing resources; see [import](import.md). Official reference: [State](https://developer.hashicorp.com/terraform/language/state) and [state commands](https://developer.hashicorp.com/terraform/cli/commands/state).
