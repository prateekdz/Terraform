# What Is Terraform?

Terraform is an infrastructure-as-code (IaC) tool for declaring and managing infrastructure through configuration files. You describe the desired resources—such as networks, compute, DNS, or SaaS objects—and Terraform compares that configuration with its state and the remote systems to determine a set of changes.

Terraform is declarative: configuration describes the intended result, rather than a fixed sequence of imperative steps. Providers translate Terraform operations into calls to cloud and service APIs. Terraform can manage resources across multiple providers in one configuration, subject to each provider's capabilities.

## The basic cycle

1. Write or change `.tf` configuration.
2. Initialize the working directory with `terraform init` to install required providers and modules.
3. Review a proposed change with `terraform plan`.
4. Apply an approved plan with `terraform apply`.
5. Inspect outputs and keep configuration, state, and provider versions under control.

Terraform stores bindings between configuration addresses and remote objects in state. State is operational data, not disposable cache: protect it, back it up, and use a supported remote backend with locking for shared work. See [Terraform architecture](terraform-architecture.md), [workflow](../02-fundamentals/terraform-workflow.md), and [state commands](../04-commands-and-workflow/state.md).

## Where it fits

Terraform is useful for repeatable provisioning, reviewable infrastructure changes, and managing dependencies between resources. It is not a configuration-management agent: it generally provisions resources and records their identity rather than continuously logging into servers to enforce operating-system settings. Tools such as Ansible may complement it; see [Terraform vs. Ansible](terraform-vs-ansible.md).

Terraform does not make an unsafe plan safe automatically. Review replacements, deletions, permissions, costs, and provider-specific behavior before approval. Avoid putting secrets in source control or outputs, and do not treat a successful plan as a guarantee that a remote API will accept every operation.

## Version context

This guide uses Terraform CLI **1.17.3** (checked 2026-12-10). Provider releases have separate versioning and compatibility rules. Consult the official [Terraform documentation](https://developer.hashicorp.com/terraform/docs) and each provider's documentation for details.
