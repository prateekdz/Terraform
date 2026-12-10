# Terraform with Azure DevOps

Azure Pipelines can enforce approvals through environments, protected variable groups, and service connections. Keep Terraform plans as protected artifacts and require a separate deployment stage.

## Pipeline outline

```yaml
trigger:
  branches:
    include: [main]

pr:
  branches:
    include: ["*"]

pool:
  vmImage: ubuntu-latest

variables:
  TF_IN_AUTOMATION: "1"

stages:
  - stage: Validate
    jobs:
      - job:
        steps:
          - task: TerraformTaskV4@4
            inputs:
              provider: azurerm
              command: validate

  - stage: Plan
    dependsOn: Validate
    jobs:
      - deployment: Plan
        environment: terraform-plan
        strategy:
          runOnce:
            deploy:
              steps:
                - checkout: self
                - script: terraform version
                - script: terraform init -input=false -reconfigure
                - script: terraform plan -input=false -lock=true -out="$(Pipeline.Workspace)/tfplan"
                - publish: "$(Pipeline.Workspace)/tfplan"
                  artifact: terraform-plan

  - stage: Apply
    dependsOn: Plan
    condition: and(succeeded(), eq(variables['Build.SourceBranch'], 'refs/heads/main'))
    jobs:
      - deployment: Apply
        environment: production
        strategy:
          runOnce:
            deploy:
              steps:
                - checkout: self
                - download: current
                  artifact: terraform-plan
                - script: terraform init -input=false -reconfigure
                - script: terraform apply -input=false -lock=true -lock-timeout=5m "$(Pipeline.Workspace)/terraform-plan/tfplan"
```

This outline requires adaptation to your variable, backend, and artifact layout. Azure DevOps task names and versions should be pinned or replaced with an approved local tool installer.

## Identity and state

- Prefer a workload identity federation service connection for Azure or federated credentials for AWS/GCP jobs.
- Scope service connections to the intended Azure subscription/resource group and protect them in an environment.
- Use Azure Blob Storage with Azure AD authorization, TLS, soft delete, and versioning for Terraform state.
- Use a different service connection for plan and apply when rights differ.
- Store backend keys only in Key Vault-backed variables or workload identity; do not place them in YAML or inline scripts.

Prevent parallel deployments with Azure environment approvals and a deployment pool/lock. Azure DevOps supports agent, variable, and environment protection. PR builds may validate and plan read-only, but must never acquire apply credentials or publish a deployable plan to a less-trusted pipeline.

Reference: [Azure Pipelines environments](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/environments), [service connections](https://learn.microsoft.com/en-us/azure/devops/pipelines/library/service-endpoints), and [OIDC/service connection guidance](https://learn.microsoft.com/en-us/azure/devops/pipelines/release/deploy-using-azure-service-connection).
