# Expressions and References

Terraform expressions compute values from literals, variables, resources, data sources, locals, functions, and operators. Expressions appear in argument values and can build implicit dependency edges.

```hcl
variable "environment" {
  type = string
}

locals {
  labels = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "example_service" "api" {
  name = "${var.environment}-api"
  tags = local.labels
}
```

References use namespaces such as `var.`, `local.`, `data.`, and resource addresses. A resource reference such as `example_network.app.id` both obtains an attribute and indicates that the network must be available before the dependent operation. Terraform infers this dependency from the expression.

## Types and unknown values

Expressions have types (string, number, bool, list, map, object, tuple, or set). Terraform may not know a value until apply—for example, a generated ID. Such an unknown value is a planned placeholder, not an empty string. Plans can therefore show `(known after apply)`. Avoid relying on values that are unknown when a `for_each` key or other plan-time identity must be determined.

Operators include arithmetic, comparisons, logical operators (`&&`, `||`, `!`), and conditional expressions. Functions transform values; see [functions](functions.md). Terraform does not support user-defined functions.

## Best practices

- Prefer direct references over manual dependency declarations.
- Keep expressions readable; use locals for meaningful reused calculations.
- Add explicit conversions when input types are ambiguous.
- Check null and unknown behavior when values are optional or computed.
- Use `terraform console` for expression exploration without changing infrastructure.

Official reference: [Expressions](https://developer.hashicorp.com/terraform/language/expressions). Related: [types and values](types-and-values.md), [for expressions](../03-terraform-language/for-expressions.md).
