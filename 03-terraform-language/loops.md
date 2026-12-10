# Iteration: `count`, `for_each`, and `for`

Terraform provides declarative iteration to create instances or transform values. The main choices are resource/module meta-arguments `count` and `for_each`, and `for` expressions that construct collections.

## `count`

```hcl
resource "example_worker" "pool" {
  count = var.worker_count
  name  = "worker-${count.index}"
}
```

`count` addresses instances by numeric index. It is suitable for interchangeable instances, but inserting or removing an item in an indexed list can shift identities and cause unexpected changes.

## `for_each`

```hcl
resource "example_worker" "pool" {
  for_each = var.workers
  name     = each.key
  size     = each.value.size
}
```

`for_each` uses stable keys from a map or set of strings. Terraform must know those keys during planning. This is generally better for named instances with distinct settings.

## `for` expressions

```hcl
locals {
  worker_names = [for key, worker in var.workers : "${key}-${worker.size}"]
}
```

For expressions create lists, tuples, maps, or objects from an input collection. They may filter elements with an `if` clause. See [for expressions](for-expressions.md) for grouping and examples.

Choose the construct based on identity, not merely syntax preference. Avoid index-based IDs for long-lived resources and avoid unknown computed values as keys. Official reference: [Meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).
