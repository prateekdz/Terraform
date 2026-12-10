# `terraform destroy`

**Destructive operation:** `terraform destroy` removes resources managed by the active Terraform configuration and state, subject to provider behavior and lifecycle constraints. It can cause irreversible data loss, downtime, and financial or contractual consequences.

The command is an alias for `terraform apply -destroy`. Do not run it against a real environment unless teardown is explicitly authorized, the correct workspace/backend/account is confirmed, and recovery requirements have been reviewed.

Safer review sequence:

```shell
terraform plan -destroy
```

Inspect the destroy plan, including dependencies, retained objects, data-bearing services, and resources that may be shared. The plan command does not execute the teardown. If an authorized operator later chooses to proceed, use the normal apply approval process and follow local change controls; this guide does not recommend running destructive commands as a test.

`lifecycle { prevent_destroy = true }` can block certain planned deletions but is not a backup or universal protection. Back up or export required data independently, understand retention policies, and plan recovery before deletion.

Avoid `-target` as a casual way to destroy a subset; targeting can leave inconsistent dependencies or partial infrastructure. For selective removal, first understand resource ownership and the complete plan.

Official reference: [destroy command](https://developer.hashicorp.com/terraform/cli/commands/destroy). See [plan](plan.md) and [state](state.md).
