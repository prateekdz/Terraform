# Azure Terraform Example

## Cost and credential warning

**Before `apply`**, authenticate with Azure CLI or workload identity and select an isolated subscription. Do not put client secrets in HCL or tfvars. A resource group itself is generally not a billable resource, but subsequent resources could incur charges; this example stops at the resource group.

Review the subscription, location, permissions, and plan. Azure CLI example:

```shell
az login
az account set --subscription "<subscription-id>"
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Baseline: Terraform CLI 1.17.3 checked 2026-12-10; AzureRM provider `~> 4.0`. The example was not claimed as tested here.

Official references: [AzureRM provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs), [Azure authentication](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/azure_cli), [Azure cost management](https://learn.microsoft.com/azure/cost-management-billing/).
