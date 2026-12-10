# Conditional Expressions

Terraform's conditional expression selects one of two values:

```hcl
condition ? true_value : false_value
```

For example:

```hcl
locals {
  instance_size = var.is_production ? "large" : "small"
}
```

The condition must evaluate to a boolean. Both result expressions must have compatible types so Terraform can determine one result type. A conditional is an expression, not a statement; it returns a value and cannot contain arbitrary imperative actions.

## Optional resources and values

A common pattern uses a boolean input with `count`:

```hcl
resource "example_monitor" "optional" {
  count = var.enable_monitoring ? 1 : 0

  name = "app-monitor"
}
```

Because `count` creates a list of instances, references must account for zero or one instance, for example with `one(example_monitor.optional[*].id)` where appropriate. If the object is optional and has a stable key, `for_each` can be a clearer alternative.

Conditional branches may contain values that are unknown during planning; the final selection may therefore also be unknown. Avoid hiding type mismatches or invalid assumptions in a branch.

## Common mistakes

- Using `=` where the conditional operator `? :` is required.
- Returning incompatible types from the true and false branches.
- Assuming `&&` or `||` always protects invalid attribute access; use `try` or a conditional with type-safe branches when needed.
- Forgetting that an optional `count` resource has a different reference shape.

Official reference: [Conditional expressions](https://developer.hashicorp.com/terraform/language/expressions/conditionals). Related: [types](../02-fundamentals/types-and-values.md), [loops](loops.md).
