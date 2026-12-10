# `terraform init`

`terraform init` prepares a working directory for Terraform operations. It initializes the configured backend (unless disabled), installs required providers, downloads modules, and creates or updates local initialization metadata.

```shell
terraform init
```

Run it when first working in a configuration, after adding/changing required providers or modules, and when backend settings change. Commit `.terraform.lock.hcl` so provider selections and checksums are consistent across contributors. The `.terraform/` directory is local initialization data and should not be committed.

## Useful options

- `-upgrade`: consider newer provider/module versions allowed by constraints; review the resulting lock-file changes.
- `-reconfigure`: disregard previously initialized backend configuration and configure again. Use only when you understand the state location implications.
- `-migrate-state`: attempt to copy existing state to a newly configured backend; back up and follow the migration prompts carefully.
- `-backend=false`: initialize providers/modules without configuring a backend, for limited validation use cases.

Do not use `-upgrade` as a routine substitute for controlled dependency review. Do not copy state manually between backends. Backend migration can affect the authoritative state location and should be planned.

## Common errors

- Running from the wrong module directory.
- Missing network access to a registry or source.
- Conflicting provider constraints or lock-file selections.
- Changing backend settings without reinitializing.

Official reference: [init command](https://developer.hashicorp.com/terraform/cli/commands/init). See [providers](../02-fundamentals/providers.md) and [workflow](../02-fundamentals/terraform-workflow.md).
