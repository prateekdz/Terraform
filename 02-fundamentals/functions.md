# Built-in Functions

Terraform includes built-in functions for transforming strings, numbers, collections, files, and encoded data. Functions do not create infrastructure; their results are values used by expressions.

```hcl
locals {
  normalized_name = lower(trimspace(var.name))
  subnet_count    = length(var.subnet_cidrs)
  first_subnet    = element(var.subnet_cidrs, 0)
  labels          = merge(var.common_tags, { ManagedBy = "Terraform" })
}
```

Function calls use `function_name(arg1, arg2)`. Common families include:

- Strings: `lower`, `upper`, `trimspace`, `replace`, `format`, `join`, `split`.
- Collections: `length`, `merge`, `keys`, `values`, `contains`, `flatten`, `distinct`, `sort`.
- Numeric: `min`, `max`, `ceil`, `floor`.
- Encoding and decoding: `jsonencode`, `jsondecode`, `yamlencode`, `yamldecode`.
- Filesystem: `file`, `fileset`, `templatefile`.

Use a function only when it improves clarity and its input assumptions are satisfied. For example, indexing an empty collection can fail; `try` or `lookup` should not be used to hide a broken data contract. Functions that read files operate on files available to Terraform at evaluation time and should not be treated as a general runtime file service.

`terraform console` is a convenient way to inspect expressions and function results. It can read the initialized configuration and state, so avoid sharing sensitive console output. The console does not apply changes.

See the [function reference](https://developer.hashicorp.com/terraform/language/functions) for exact arguments and behavior, and [expressions](expressions.md).
