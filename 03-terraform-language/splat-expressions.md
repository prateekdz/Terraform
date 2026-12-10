# Splat Expressions

Splat expressions provide concise attribute access across multiple elements in a list or tuple of objects.

```hcl
locals {
  worker_ids = example_worker.pool[*].id
}
```

The full splat form `[*]` maps an attribute access over each element. The legacy splat form `.*` has different traversal behavior in some expressions and is generally less clear; prefer full splats for new configuration.

Splat expressions work naturally with collections of resource instances created using `count`, which are list-shaped. A `for_each` resource is map-shaped; use a `for` expression to iterate its keys or values:

```hcl
locals {
  worker_ids_by_name = {
    for name, worker in example_worker.pool :
    name => worker.id
  }
}
```

For a single optional object, splatting the object yields a zero-or-one-element tuple, which can be useful for normalization. Still, be explicit about absent values and type expectations.

## Common errors

- Applying `[*]` to a map and expecting list semantics.
- Forgetting that a resource using `count` is a collection even when `count = 1`.
- Confusing the `[*]` operator with multiplication or a wildcard in a provider query.

Official reference: [Splat expressions](https://developer.hashicorp.com/terraform/language/expressions/splat). See [for expressions](for-expressions.md) and [optional resources](conditionals.md).
