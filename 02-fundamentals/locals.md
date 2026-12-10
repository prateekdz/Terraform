# Local Values

Local values assign names to expressions for reuse within a module. They can improve readability and centralize derived values, but they are not caller-configurable inputs.

```hcl
locals {
  common_tags = {
    Application = var.application
    Environment = var.environment
  }

  name_prefix = "${var.application}-${var.environment}"
}

resource "example_service" "app" {
  name = "${local.name_prefix}-api"
  tags = local.common_tags
}
```

Declare one or more local values inside a `locals` block; reference them as `local.name`. Multiple blocks are allowed, and a local can use variables, resources, data sources, and other locals. Dependencies follow the referenced values. Do not create circular local references.

## When to use locals

Use locals for repeated expressions, normalized values, derived maps, and readable intermediate calculations. Use input variables for values callers should set; use outputs for values callers should receive. A local does not create an independently managed object and does not have a separate state address.

## Pitfalls

- Over-abstracting simple expressions into many layers of locals, making evaluation harder to follow.
- Treating a local as a configurable default for callers (use a variable instead).
- Building sensitive strings in locals and assuming they are protected; sensitivity can propagate through expressions, but state remains sensitive data.
- Making a local depend on a resource that is unknown until apply, then assuming the value is available at plan time.

Official reference: [Local values](https://developer.hashicorp.com/terraform/language/values/locals). See [variables](variables.md) and [expressions](expressions.md).
