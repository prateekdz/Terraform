# Infrastructure as Code

Infrastructure as code (IaC) means defining infrastructure in machine-readable, reviewable files and using tools to provision or change real systems. Terraform configuration records intent; the provider and platform APIs perform the actual operations.

## Why use it?

- **Repeatability:** the same reviewed configuration can be used to build equivalent environments.
- **Review:** changes can be version-controlled, peer-reviewed, and checked in CI.
- **Consistency:** shared modules and conventions reduce configuration drift between environments.
- **Traceability:** code review and plan artifacts help explain why a change was proposed.
- **Automation:** plans and applies can be integrated into controlled release workflows.

IaC does not eliminate operational risk. A syntactically valid change may still be expensive, insecure, or destructive. Provider behavior can change, remote APIs can fail, and state may not reflect out-of-band changes until refreshed.

## Declarative and imperative approaches

Terraform is primarily declarative: configuration expresses desired resources, and Terraform derives an execution graph. An imperative script instead describes operations in order. Declarative tools can often infer dependencies and detect drift, but they require accurate configuration and state.

Example:

```hcl
resource "example_network" "app" {
  name = "app-network"
  cidr = "10.20.0.0/16"
}
```

The resource's exact fields depend on the provider. The example is illustrative, not tied to a real provider.

## A safe IaC practice

1. Keep configuration in version control; never commit state, credentials, or secret variable files.
2. Pin compatible provider versions and commit `.terraform.lock.hcl`.
3. Run `terraform fmt`, `terraform validate`, and a plan in the intended environment.
4. Inspect the complete plan, including replacements and deletes, before applying.
5. Use remote state with access controls, encryption, and locking for collaboration.
6. Make changes in small increments and maintain a recovery process.

IaC manages only what its configuration and state model. Record imported or manually created objects deliberately; do not assume Terraform automatically discovers everything in an account. Start with [Terraform workflow](../02-fundamentals/terraform-workflow.md) and [state](../04-commands-and-workflow/state.md).

Official references: [Terraform overview](https://developer.hashicorp.com/terraform/intro), [configuration language](https://developer.hashicorp.com/terraform/language), and [best practices](https://developer.hashicorp.com/terraform/tutorials/certification-003/best-practices).
