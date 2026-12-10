# Terraform vs. Ansible

Terraform and Ansible solve related but different automation problems. Terraform is an infrastructure provisioning and lifecycle tool; Ansible is commonly used for configuration management, software deployment, and orchestration. They can be used together when ownership boundaries are clear.

| Concern | Terraform | Ansible |
|---|---|---|
| Typical model | Declarative resource graph | Playbooks describing tasks, often idempotent |
| Main target | Cloud, network, SaaS, and other provider resources | Hosts, services, and tasks reachable through modules/collections |
| State | Tracks resource-to-object bindings and lifecycle metadata | Usually executes tasks without Terraform-style resource state |
| Strength | Planning and lifecycle of infrastructure objects | Configuring machines and coordinating operational tasks |
| Change preview | `terraform plan` predicts provider-managed changes | Check mode can preview some tasks, with module-specific limits |

Use Terraform to create a virtual network, instance, or managed service when a provider exposes it as a resource. Use Ansible to configure packages, files, users, and services on an operating system when that is the intended division of responsibility. Terraform provisioners exist but are a last resort; they are not a general replacement for configuration-management tools.

## Combining tools

A common design is to have Terraform create infrastructure and publish narrowly scoped connection information, then have a separate, controlled Ansible workflow configure hosts. Avoid making Terraform invoke an opaque provisioning step whose effects Terraform cannot model. Ensure each object has one authoritative owner to prevent competing changes.

Example Terraform output (do not expose credentials):

```hcl
output "instance_address" {
  value = example_instance.app.private_address
}
```

Outputs may contain sensitive values; marking one `sensitive = true` hides it in common CLI displays but does not encrypt it in state. See [outputs](../02-fundamentals/outputs.md).

## Decision guide

- Choose Terraform when lifecycle planning and stateful infrastructure management are central.
- Choose Ansible when configuring existing hosts or running host-level tasks is central.
- Use both only with explicit ownership, interfaces, and failure handling.

Official references: [Terraform provisioners](https://developer.hashicorp.com/terraform/language/provisioners), [Ansible documentation](https://docs.ansible.com/ansible/latest/index.html).
