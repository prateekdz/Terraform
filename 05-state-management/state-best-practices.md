# State management best practices

Design state around ownership and change boundaries. A state should be operated by a clearly identified team or automation role, with a limited set of resources that are planned and changed together. Smaller independent states reduce blast radius but add cross-stack interfaces and coordination; do not create one state per resource by default.

For example, configure an encrypted, locked state object per production stack:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

## Safe operating pattern

- Use a remote backend with locking for shared environments. For S3, prefer `use_lockfile = true`; DynamoDB locking is legacy/deprecated for new configurations. Coordinate migration before retiring existing DynamoDB locks.
- Restrict state read and write access, encrypt state and backups, and keep credentials out of HCL and source control.
- Pin provider selections with the committed `.terraform.lock.hcl`; use deliberate provider upgrade reviews.
- Review plans and apply from the same commit, workspace, backend, and variable set. Serialize writers; avoid speculative runs that can accidentally apply.
- Use separate accounts/permissions and state keys for production versus nonproduction. A workspace name is not an authorization boundary.
- Keep backups for a defined recovery window. Verify restore procedures and limit backup access because copies contain secrets.
- Treat resource renames and ownership changes as state migrations. Prefer `moved` blocks for address refactors; use `removed` blocks when intentionally relinquishing management.

## Cross-stack data

Prefer explicit, versioned interfaces over broad state reads. If `terraform_remote_state` is used, understand that the reader must be authorized for the whole state object, not only its outputs. Publish only necessary values through a controlled parameter or service-discovery store when consumers should not read full state.

## CLI versus hosted workflows

Terraform CLI users are responsible for backend storage, access policy, locking, backup, and execution coordination. HCP Terraform and Terraform Enterprise provide remote workspace/run and collaboration capabilities, but require platform permissions and workspace design; those features are distinct from an arbitrary CLI backend. Document which system owns runs and state, and avoid mixing workflows without a deliberate migration plan.

**Common pitfalls:** running local state against a production backend accidentally, using `-lock=false`, committing state as a backup, sharing one state across unrelated teams, and assuming `sensitive` values are absent from state. Validate the selected workspace with `terraform workspace show` and inspect the planned changes before apply.

**References:** [State](https://developer.hashicorp.com/terraform/language/state), [Backends](https://developer.hashicorp.com/terraform/language/backend), [Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces), [State refactoring](https://developer.hashicorp.com/terraform/language/moved).
