# Terraform Functions Quick Reference

Functions are HCL built-ins and are evaluated by Terraform. Test edge cases with `terraform console`.

## Collections

| Function | Example |
|---|---|
| `concat` | `concat(["a"], ["b"])` |
| `flatten` | `flatten([["a"], ["b"]])` |
| `keys` / `values` | `keys(var.map)`, `values(var.map)` |
| `length` | `length(var.items)` |
| `lookup` | `lookup(var.map, "key", "default")` |
| `merge` | `merge(var.defaults, var.overrides)` |
| `sort` / `distinct` | `sort(var.items)`, `distinct(var.items)` |
| `toset` / `tolist` / `tomap` | convert collection types when appropriate |

## Strings and encoding

`format`, `formatlist`, `join`, `split`, `replace`, `lower`, `upper`, `trim`, `trimprefix`, `trimsuffix`, `substr`, `startswith`, `endswith`, `regex`, `regexall`, `base64encode`, `base64decode`, `jsonencode`, `jsondecode`, `yamlencode`, `yamldecode`.

```hcl
format("%s-%03d", var.name, var.number)
join(",", var.values)
lower(trim(var.name))
jsonencode({ Enabled = true })
```

## Numbers and network

`abs`, `ceil`, `floor`, `max`, `min`, `parseint`, `pow`, `signum`; `cidrhost`, `cidrnetmask`, `cidrsubnet`, `cidrcontains`, `can`, `try`.

```hcl
cidrsubnet("10.0.0.0/16", 8, 2) # "10.0.2.0/24"
cidrhost("10.0.2.0/24", 5)
can(cidrhost(var.cidr, 0))
```

## Type and time

`type`, `nonsensitive`, `sensitive`, `timestamp` is sensitive to drift/replans and must not be used for stable identifiers. `plantimestamp` is stable during one plan but not suited for secrets or durable names. Provider resources or data sources may provide safer time/value semantics.

Official references:
- [Functions](https://developer.hashicorp.com/terraform/language/functions)
- [Type conversion](https://developer.hashicorp.com/terraform/language/expressions/type-constraints)
