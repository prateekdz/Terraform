# For Expressions

A `for` expression transforms a list, tuple, set, or map into another collection. It can be used in a local, argument, output, or other expression context.

## Constructing a list or tuple

```hcl
locals {
  upper_names = [for name in var.names : upper(name)]
}
```

## Constructing a map or object

```hcl
locals {
  sizes_by_name = {
    for name, worker in var.workers :
    name => worker.size
  }
}
```

Use `if` to filter elements:

```hcl
locals {
  enabled_names = [
    for name, worker in var.workers : name
    if worker.enabled
  ]
}
```

Map/object construction requires unique keys unless grouping is used. Add `...` after the value expression to group duplicate keys into lists:

```hcl
locals {
  names_by_size = {
    for name, worker in var.workers :
    worker.size => name...
  }
}
```

The input variable's type and ordering matter: list transformations preserve iteration order; maps and sets have their own ordering semantics. If the result becomes a `for_each` collection, ensure all keys are stable and known during planning.

For expressions are not the same as `dynamic` blocks. They produce values; dynamic blocks produce provider-defined nested blocks. Official reference: [For expressions](https://developer.hashicorp.com/terraform/language/expressions/for). See [collections](collections.md) and [dynamic blocks](dynamic-blocks.md).
