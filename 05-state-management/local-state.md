# Local state

Without a remote backend, Terraform CLI normally writes state to `terraform.tfstate` in the working directory. Local state is convenient for experiments and single-user work, but it does not provide safe team collaboration, shared locking, or centrally managed access.

The local backend can be made explicit, though it is already the default:

```hcl
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
```

## Keep local state private

Ignore state, backup state, plans, and variable files in version control. The repository's ignore rules should include at least:

```gitignore
*.tfstate
*.tfstate.*
*.tfplan
*.tfvars
*.tfvars.json
.terraform/
```

Review the actual ignore policy before relying on it; required non-secret example variable files can be committed by using explicit allow rules. Do not ignore `.terraform.lock.hcl`: it records provider selections and is normally committed.

Local state may contain passwords, tokens, private keys, and provider-returned sensitive attributes. Store it on an encrypted device with filesystem permissions limited to the operator. Do not email it, upload it to general-purpose file sharing, or paste it into support tickets. Backups and editor history can preserve copies after the main file is deleted.

```powershell
terraform workspace show
terraform state list
terraform state pull
```

`state pull` writes raw state to standard output, so avoid logging or redirecting it casually. State files are JSON, but direct editing is unsafe: Terraform expects internal lineage, serial, and schema details to remain consistent.

## Limitations and transition

Local state locking only coordinates operations using the same local state implementation; it is not a distributed lock for a team. Concurrent applies from different machines can race or overwrite changes. Use a remote backend before parallel or routine team operations. A backend migration is normally performed with `terraform init -migrate-state` after configuring the destination; review the migration prompt and preserve a protected backup.

State workspaces in local mode create distinct local state snapshots, but they do not create isolated credentials, permissions, or infrastructure. Do not treat workspace names as security boundaries.

**Pitfalls:** a local state file can be lost when a workstation is replaced, and keeping a copy in Git is not a safe backup strategy. A stale copy can cause incorrect plans if restored without checking its lineage, serial, and the actual infrastructure.

**References:** [State](https://developer.hashicorp.com/terraform/language/state), [Backend configuration](https://developer.hashicorp.com/terraform/language/backend), [State pull](https://developer.hashicorp.com/terraform/cli/commands/state/pull), [Ignore files](https://developer.hashicorp.com/terraform/cli/config/config-file#ignore-configuration).
