# Terraform for Google Cloud

Google Cloud Terraform deployments require explicit organization, folder, project, region, and identity context. The provider manages Google Cloud APIs and resources; it does not infer the target project from resource names.

## Configuration

```hcl
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
```

Pin exact provider versions for production. Use the beta provider only for an explicit beta resource and separate provider upgrade testing.

## Authentication

Local options include Application Default Credentials and gcloud authentication. In CI, use Workload Identity Federation and short-lived credentials:

- The CI identity exchanges an OIDC token for Google credentials.
- Add audience, issuer, repository/workload, and branch restrictions.
- Bind only the required IAM roles.
- Do not download or commit service account key JSON.

Verify context before planning:

```bash
gcloud config get-value project
gcloud auth list
```

Service accounts, user identities, and infrastructure projects are separate. A Terraform deploy identity should not be the runtime identity assigned to workloads unless the risk model requires it.

## Remote state

Use a GCS bucket dedicated to Terraform state:

```hcl
terraform {
  backend "gcs" {}
}
```

```bash
terraform init -reconfigure \
  -backend-config="bucket=example-prod-tfstate" \
  -backend-config="prefix=network"
```

Protect state with uniform bucket-level access, object versioning, encryption, logging, retention, and least-privilege IAM. Terraform state locking in GCS is built into supported backend operations.

## Organization and blast radius

- Use project ID, not only project name or number.
- Keep organization/folder IAM separate from workload project modules.
- Use `google_organization_iam_*`, `google_project_iam_*`, and service resources only with reviewed blast radius.
- Use provider aliases for distinct projects.
- Define project, region, labels, and environment variables centrally.
- Use APIs and service enablement as explicit resource dependencies.

## Safe workflow

```bash
terraform fmt -check -recursive
terraform init -input=false -reconfigure
terraform validate
terraform plan -input=false -lock=true -out=plan.tfplan
terraform apply -input=false -lock=true plan.tfplan
```

Do not grant broad `roles/owner` or `roles/editor` to the CI identity. Prefer targeted roles and test provider upgrades in an isolated project.

Reference: [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs), [provider authentication](https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/provider_reference), [GCS backend](https://developer.hashicorp.com/terraform/language/settings/backends/gcs), [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation).
