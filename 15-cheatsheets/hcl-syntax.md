# HCL Syntax Cheat Sheet

Terraform HCL is declarative: blocks declare objects and expressions calculate values. Modern syntax does not require `${}` around plain references.

## Blocks

```hcl
terraform {
  required_version = ">= 1.17.3, < 2.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "name" {
  type        = string
  description = "A name"
  default     = "lab"
}

locals {
  tags = { ManagedBy = "terraform" }
}

resource "aws_s3_bucket" "example" {
  bucket_prefix = var.name
  tags          = local.tags
}

output "bucket_name" {
  value = aws_s3_bucket.example.id
}
```

## Types

`string`, `number`, `bool`, `null`, `list(T)`, `set(T)`, `map(T)`, `tuple([...])`, `object({...})`, `any`, and `optional(T, default)` in supported object types.

## Expressions

```hcl
var.enabled ? "on" : "off"
aws_instance.app[*].id
[for name in var.names : upper(name)]
{ for k, v in var.services : k => v if v.enabled }
merge(var.defaults, var.overrides)
try(var.optional_value, "fallback")
can(regex("^[a-z]+$", var.value))
```

## Collection meta-arguments

```hcl
resource "aws_instance" "indexed" {
  count = var.create ? 2 : 0
}

resource "aws_instance" "named" {
  for_each = toset(var.instance_names)
  tags     = { Name = each.value }
}
```

Use stable `for_each` keys; list indexes with `count` can shift addresses.

## Lifecycle

```hcl
lifecycle {
  create_before_destroy = true
  prevent_destroy       = true
  ignore_changes        = [tags]
  replace_triggered_by  = [terraform_data.revision]
}
```

Lifecycle settings do not make provider-immutable resources reversible and do not replace backups.

Official references:
- [HCL syntax](https://developer.hashicorp.com/terraform/language/syntax)
- [Expressions](https://developer.hashicorp.com/terraform/language/expressions)
- [Resource behavior](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)
