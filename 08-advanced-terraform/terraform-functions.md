# Terraform functions

Terraform functions transform values in expressions. They are useful for normalization, lookup, collection operations, and safe defaults, but should not be used to obscure configuration intent. Terraform has no user-defined function syntax; use locals for named intermediate values and child modules for reusable infrastructure behavior.

```hcl
locals {
  normalized_name = lower(replace(trimspace(var.name), " ", "-"))
  selected_ami    = lookup(var.ami_by_region, var.region, null)
  subnet_cidrs    = [for cidr in var.subnet_cidrs : trimspace(cidr)]
}

resource "aws_security_group" "app" {
  name = local.normalized_name
  vpc_id = var.vpc_id
}
```

Common families include string functions (`lower`, `replace`, `format`), collection functions (`merge`, `keys`, `values`, `flatten`, `distinct`), numeric functions (`min`, `max`, `ceil`), and encoding functions (`jsonencode`, `base64encode`). `try` is best for concise fallback when an expression may be absent; `can` is useful in validation to test whether evaluation succeeds. Neither should mask invalid data with arbitrary defaults.

Use `file` and `templatefile` only for files available before the Terraform run; Terraform does not wait for a resource to create a file. Prefer `jsonencode` over hand-built JSON strings. Values passed through state remain subject to state confidentiality, regardless of the function used.

**Pitfalls:** `lookup` can return `null` and trigger downstream errors; validate required keys. `toset` removes ordering and duplicates. Avoid overusing `try` around entire objects because it can conceal typos and schema changes.

**References:** [Built-in functions](https://developer.hashicorp.com/terraform/language/functions), [Expressions](https://developer.hashicorp.com/terraform/language/expressions), [Type conversion](https://developer.hashicorp.com/terraform/language/expressions/type-constraints).
