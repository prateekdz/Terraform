# Terraform for Microsoft Azure

Azure Terraform deployments should distinguish Azure Resource Manager resource providers, authentication, subscriptions, tenant boundaries, and state scope. The `azurerm` provider manages Azure resources through ARM; the `azuread` provider manages Microsoft Entra identities.

## Version baseline

Use Terraform CLI 1.17.3, the committed provider lock file, and an explicit provider configuration:

```hcl
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}
```

Pin exact provider versions for production and test upgrades in isolation.

## Authentication

Prefer:

- Azure CLI for local interactive work.
- Managed identity or workload identity federation for CI.
- Environment variables or OIDC-backed service principals where the platform supports federation.

Do not place a client secret or certificate private key in configuration or state. Verify the target identity:

```bash
az account show --output table
```

The Azure DevOps or GitHub identity is an operator for Terraform; it is separate from the Azure Resource Manager resources being managed.

## Remote state

Use Azure Blob Storage in a dedicated state subscription/account:

```hcl
terraform {
  backend "azurerm" {}
}
```

Initialize from explicit environment-specific values:

```bash
terraform init -reconfigure \
  -backend-config="resource_group_name=rg-terraform-state" \
  -backend-config="storage_account_name=sttfstateprod" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=prod/network.tfstate"
```

Enable encryption at rest, soft delete/versioning, private connectivity where required, and RBAC separation. Grant data-plane storage access to CI, not just the Azure tenant user.

## Organization

- Pin subscriptions and tenant IDs per root module.
- Use resource groups to organize lifecycle and RBAC, not as an implicit Terraform boundary.
- Keep `azurerm`, `azuread`, and Azure Policy responsibilities in separately reviewed modules when they have different privileges.
- Use provider aliases for explicit cross-subscription targets.
- Record region, environment, owner, and cost tags.

## Safe workflow

```bash
terraform fmt -check -recursive
terraform init -input=false -reconfigure
terraform validate
terraform plan -input=false -lock=true -out=plan.tfplan
terraform apply -input=false -lock=true plan.tfplan
```

Apply only after approval, preferably from a protected deployment identity. Never embed a subscription ID or secret in a plan artifact and consider plan data sensitive.

Reference: [azurerm provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs), [Azure authentication](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/authentication), [Azure backend](https://developer.hashicorp.com/terraform/language/settings/backends/azurerm).
