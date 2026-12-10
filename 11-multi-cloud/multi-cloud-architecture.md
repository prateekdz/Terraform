# Multi-Cloud Terraform Architecture

Multi-cloud Terraform should be a deliberate operating model, not a single provider block. Separate provider identities, state, blast radius, and workflows by cloud and environment.

## Choose boundaries

| Boundary | Recommended scope |
|---|---|
| Organization/root | shared control plane, provider identities, policy |
| Cloud account/subscription/project | each root module state |
| Environment | dev, staging, production |
| Network | separate connectivity and state ownership |
| Application | application resources and runtime identities |
| Shared platform | cluster, DNS, monitoring, secret manager |

Do not store AWS, Azure, and GCP production resources in one root state unless a cross-cloud transaction is intentional. One plan should not have authority over every cloud.

## Layout

```text
modules/
  aws-network/
  azure-network/
  gcp-network/
  application/
env/
  dev/
  staging/
  prod/
```

Use modules for reusable behavior, not to hide provider and identity boundaries. Cross-cloud references should use explicit, reviewed data sources or outputs.

## State

Each cloud root module can use its native remote backend:

- AWS: S3 with native `use_lockfile = true` locking for new configurations;
  DynamoDB-based S3 locking is deprecated and should only be retained during a
  coordinated migration from older Terraform clients.
- Azure: Azure Blob Storage with lease/lock support.
- GCP: GCS.
- Kubernetes: remote backend plus namespace/RBAC separation.

Backends need encryption, versioning, backup, locking, and identity separation. Never use the managed infrastructure itself as the state backend in a way that makes state creation and recovery circular.

## Identity

Use OIDC/workload identity:

- CI exchanges a repository/environment identity for a cloud role.
- AWS identity target is an IAM role.
- Azure identity target is a workload identity or managed identity.
- GCP identity target is a WIF principal mapped to an IAM identity.

Never distribute static keys. Provider credentials should be scoped to one root module and account/subscription/project.

## Provider patterns

```hcl
provider "aws" {
  region = var.aws_region
}

provider "azurerm" {
  features {}
  subscription_id = var.azure_subscription_id
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}
```

Each provider is real cloud hosting and API scope. Pin versions and run provider-specific drift plans. Provider aliases make tenancy clear; do not rely on ambient credentials.

## Governance

- Centralize tagging and policy libraries, but enforce provider-native policies independently.
- Use consistent environment names while preserving cloud-native identifiers.
- Maintain separate dashboards and cost ownership.
- Require cross-cloud change approval because a DNS, identity, or network dependency may fail outside the primary provider.
- Test failover; do not claim redundancy until identity, DNS, data, and recovery dependencies are exercised.

## Workflow

```bash
terraform fmt -check -recursive
terraform init -input=false -reconfigure
terraform validate
terraform plan -input=false -lock=true -out=plan.tfplan
terraform apply -input=false -lock=true plan.tfplan
```

Use a separate CI job per provider/root module. Run in dependency order, then verify health and policy. No CI job should assume one OIDC identity has rights in every cloud.

Reference: [Terraform modules](https://developer.hashicorp.com/terraform/language/modules), [providers](https://developer.hashicorp.com/terraform/language/providers), [backends](https://developer.hashicorp.com/terraform/language/settings/backends), [workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces).
