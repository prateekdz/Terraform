# State migration

State migration changes where state is stored, how a resource is addressed, or which state owns it. Treat it as a controlled change: know the source and destination, freeze concurrent writers, make a protected backup, and verify the resulting plan before applying unrelated changes.

## Moving to a remote backend

Add the backend configuration, then initialize with migration:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/payments/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

```shell
terraform init -migrate-state
terraform workspace show
terraform state list
terraform plan
```

Read Terraform's migration prompt carefully and confirm the exact source, destination, and selected workspace. Do not run migration from a different directory or backend context by accident. For HCP Terraform/Enterprise, follow its workspace migration and execution workflow; a hosted workspace is not simply an S3 backend.

Changing backend settings may cause Terraform to request reinitialization. `terraform init -reconfigure` tells Terraform to use the current backend configuration without copying the prior state; do not use it as a substitute for `-migrate-state` when state must be preserved.

## Moving ownership between configurations

For a resource address change within one state, use a `moved` block where practical:

```hcl
moved {
  from = aws_instance.web
  to   = module.compute.aws_instance.web
}
```

For transferring an object to a different state, coordinate a freeze. Remove its binding from the old state and import the same real object into the destination, or use a carefully planned state push/pull procedure when appropriate. Keep the sequence documented and avoid a period where both states manage the same object. Never copy a state file over an active remote state.

**Pitfalls:** migration can include multiple workspaces; check all of them. A backup contains sensitive data and must be stored encrypted with restricted access and a deletion/retention plan. A successful `init` alone does not prove that the correct state or workspace was migrated; inspect addresses and run a no-change plan.

**References:** [Backend migration](https://developer.hashicorp.com/terraform/cli/commands/init#backend-initialization), [State](https://developer.hashicorp.com/terraform/language/state), [Moved blocks](https://developer.hashicorp.com/terraform/language/moved).
