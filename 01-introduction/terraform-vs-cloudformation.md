# Terraform vs. AWS CloudFormation

Terraform and AWS CloudFormation both describe infrastructure declaratively and can manage AWS resources. CloudFormation is AWS-native and uses AWS resource types; Terraform uses providers and has a broader ecosystem that can manage AWS and other platforms from a common workflow.

| Topic | Terraform | CloudFormation |
|---|---|---|
| Resource interface | AWS provider schemas and lifecycle behavior | AWS resource specifications and stack operations |
| Multi-platform | Multiple providers can be used in a configuration | Primarily AWS resource orchestration |
| State/ownership | Terraform state maps configuration addresses to objects | CloudFormation stack records resource ownership |
| Planning | `terraform plan` shows proposed provider changes | Change sets preview many stack changes |
| Templates | HCL or JSON configuration | YAML or JSON templates |

Choose CloudFormation when native stack integration, AWS service coverage, and AWS-managed stack ownership meet the requirement. Choose Terraform when its provider ecosystem, existing team workflow, or cross-platform coordination is valuable. Compare current feature support and operational constraints rather than assuming either tool supports every service or update equally.

## Important ownership rule

Do not independently manage the same resource through both Terraform and CloudFormation. Competing controllers can overwrite settings, produce confusing plans, or make deletion unsafe. When moving ownership, plan the migration explicitly, understand import/state behavior, and avoid deleting a stack or state as a shortcut.

Terraform resource example:

```hcl
resource "aws_s3_bucket" "logs" {
  bucket = "replace-with-a-globally-unique-name"
}
```

This example shows syntax only. A real bucket needs appropriate access controls, encryption, lifecycle, naming, and provider-specific review. No credentials are included.

## Decision questions

1. Is AWS-only native integration or a multi-provider workflow more important?
2. Which tool already owns the resource lifecycle?
3. Does the needed resource and update behavior exist in the current provider/service schema?
4. How will review, state/stack access, locking, drift, and recovery work?

Official references: [Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs), [CloudFormation documentation](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/Welcome.html), [Terraform import](https://developer.hashicorp.com/terraform/cli/import).
