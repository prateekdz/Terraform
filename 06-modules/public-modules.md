# Public modules

Public modules can be consumed from the public Terraform Registry or other public Git sources. A public release is a software supply-chain dependency: review ownership, source code, release history, provider constraints, issue activity, and upgrade compatibility before use.

## Use a registry module

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "prod"
  cidr = "10.70.0.0/16"
  azs  = ["us-east-1a", "us-east-1b"]
}
```

Read that module's own documentation for its actual inputs, defaults, and behavior; this snippet illustrates source/version syntax and is not a complete deployment recipe. Pin a reviewed version or narrow constraint. `terraform init` downloads module code to `.terraform/modules`; module packages are not governed by the provider lock file in the same way provider selections are.

## Publishing

A Registry-compatible public module follows the registry naming and repository conventions and includes tested examples, clear inputs/outputs, version tags, and documentation. Do not publish state, credentials, real customer identifiers, or sensitive example values. Test examples in isolated accounts and describe costs, permissions, and destructive behavior. Use secure defaults and avoid enabling public network access or broad IAM permissions silently.

Treat source changes as externally consumable code. Review the exact release and its transitive module sources before upgrading. Keep reproducibility by using a trusted registry and explicit versions rather than tracking a branch.

**Pitfalls:** a popular module is not automatically secure or compatible. Defaults may create expensive resources, replace existing resources, or grant broader access than intended. A version constraint is not proof that the module's infrastructure behavior has been reviewed.

**References:** [Terraform Registry](https://registry.terraform.io/), [Publishing modules](https://developer.hashicorp.com/terraform/registry/modules/publish), [Module sources](https://developer.hashicorp.com/terraform/language/modules/sources), [Terraform supply-chain security](https://developer.hashicorp.com/terraform/cloud-docs/workspaces/run/install-software).
