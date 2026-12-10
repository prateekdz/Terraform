# Terraform module basics

A Terraform module is a collection of `.tf` files in one directory. The root module is the directory where Terraform CLI runs; a child module is called from a `module` block. Modules package resources, inputs, outputs, and dependencies into reusable units, but a module is not a separate state or security boundary.

## Calling a child module

```hcl
module "network" {
  source = "./modules/network"

  name               = "production"
  cidr_block         = "10.40.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]
}

output "vpc_id" {
  value = module.network.vpc_id
}
```

In the child directory, declare matching inputs and outputs:

```hcl
variable "name" {
  type        = string
  description = "Name prefix for network resources."
}

output "vpc_id" {
  value       = aws_vpc.this.id
  description = "ID of the created VPC."
}
```

The child module should declare its own provider requirements (`required_providers`) but usually receive provider configurations from its caller. Terraform downloads registry or VCS modules during `terraform init`; local module paths are relative to the calling module. After changing a module source or version, initialize again.

## Design and usage

Favor a small, coherent interface with explicit types, validations, and outputs that represent useful contracts. Avoid exposing every provider argument as a variable. Use one module to own a meaningful capability, not merely wrap a single resource without adding reuse or policy.

Modules can be composed: a root module may wire networking outputs into a compute module. Keep references explicit so Terraform can infer dependencies. Do not rely on hidden state sharing between modules; all modules in one root participate in the same state and lifecycle.

**Pitfalls:** a module block's `version` argument applies to registry modules, not arbitrary local paths. A module that declares provider configurations internally is harder to reuse and can complicate `count`, `for_each`, and provider inheritance. Never treat module boundaries as IAM boundaries or secret isolation.

**References:** [Modules overview](https://developer.hashicorp.com/terraform/language/modules), [Module block](https://developer.hashicorp.com/terraform/language/modules/syntax), [Module sources](https://developer.hashicorp.com/terraform/language/modules/sources), [Module development](https://developer.hashicorp.com/terraform/language/modules/develop).
