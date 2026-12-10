# Multi-environment Terraform

Separate development, test, and production environments by account/permissions and state. Reuse modules, not necessarily one shared state. Each environment should have explicit inputs, backend identity, provider identity, and a reviewed promotion path.

One repository pattern is separate root directories:

```text
environments/
  dev/
    main.tf
    backend.hcl
    terraform.tfvars
  prod/
    main.tf
    backend.hcl
    terraform.tfvars
modules/
  app/
```

Each environment can instantiate the same module while keeping environment-specific values in its own root:

```hcl
module "app" {
  source  = "../../modules/app"
  name    = var.environment
  subnets = var.private_subnet_ids
}
```

The root can reuse the same pinned child module version while each environment provides its own values. For an S3 backend, keep bucket, key, region, encryption, and locking configuration specific and secure; supply non-secret backend settings using `terraform init -backend-config=backend.hcl`. Do not commit credentials in backend files.

Terraform CLI workspaces provide multiple state instances for one configuration, but do not change provider credentials, isolate IAM, or create strong environment boundaries. Use workspaces only when the environments truly share the same structure and access model. Separate directories, accounts, backends, and CI roles are generally clearer for production isolation.

Promote reviewed module/provider versions and configuration through environments rather than copying state. Protect production applies with approvals and concurrency controls. Keep secret values in an approved secret system and understand that values passed through Terraform may be stored in state.

**Pitfalls:** accidentally selecting the wrong workspace or backend can modify the wrong environment. Do not depend on workspace names as access control. Avoid one shared state for environments with different owners or release schedules.

**References:** [Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces), [Backends](https://developer.hashicorp.com/terraform/language/backend), [CLI workspaces](https://developer.hashicorp.com/terraform/cli/workspaces).
