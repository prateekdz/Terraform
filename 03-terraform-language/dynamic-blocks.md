# Dynamic Blocks

A `dynamic` block generates repeated nested blocks from a collection when a provider schema expects nested blocks rather than a collection-valued argument.

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules
  iterator = rule

  content {
    from_port = rule.value.from_port
    to_port   = rule.value.to_port
    protocol  = rule.value.protocol
  }
}
```

Here `ingress` is the provider-defined nested block name, and `content` describes one generated instance. The optional `iterator` name defaults to the dynamic block's label. `for_each` may iterate a list, map, or set; `rule.key` and `rule.value` refer to the current item.

## Appropriate use

Use dynamic blocks when a resource's provider schema requires repeated nested blocks and the count or values should be data-driven. If the schema accepts a list or map argument directly, use that simpler expression instead.

Dynamic blocks cannot generate Terraform meta-arguments such as `lifecycle` or `provisioner`; Terraform must process such constructs before evaluating dynamic content. They also cannot generate arbitrary top-level resources—use `for_each` on a resource block for that.

## Pitfalls

- Confusing provider-specific nested blocks with Terraform resource instances.
- Using nested dynamic blocks that obscure the resulting configuration.
- Forgetting to specify `iterator` when nested scopes make default names ambiguous.
- Assuming the provider accepts the generated shape; `terraform validate` and the provider schema still apply.

Official reference: [Dynamic blocks](https://developer.hashicorp.com/terraform/language/expressions/dynamic-blocks). Related: [collections](collections.md), [for expressions](for-expressions.md).
