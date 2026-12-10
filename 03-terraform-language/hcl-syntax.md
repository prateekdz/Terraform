# HCL Syntax

Terraform configuration is written in HashiCorp Configuration Language (HCL). HCL is a structured language of blocks, arguments, and expressions; it is not a general-purpose programming language.

## Blocks and arguments

Blocks begin with a type, optional labels, and braces. Arguments use `name = expression`.

```hcl
resource "example_service" "api" {
  name    = "api"
  enabled = true

  settings {
    size = "small"
  }
}
```

The provider schema determines which resource arguments and nested blocks are accepted. Terraform language keywords and syntax are defined by Terraform; `example_service` and its fields in this snippet are illustrative.

## Values and expressions

Strings use double quotes; numbers and booleans are unquoted. Lists use `[...]`; objects/maps use `{ key = value }`. Expressions can reference variables (`var.region`), locals (`local.tags`), data sources, resources, and functions. Strings can include interpolations such as `"${var.name}-app"`; for simple values, a direct expression is often clearer than interpolation.

Comments may use `#`, `//`, or `/* ... */`. Prefer consistent formatting with `terraform fmt`.

## Files and module boundaries

All `.tf` or `.tf.json` files in one directory form a module, regardless of filename order. A subdirectory is separate and is not included automatically. Use a `module` block to call it.

## Common syntax mistakes

- Using JSON-style `:` instead of HCL's `=` in ordinary argument/object syntax.
- Writing a bare string without quotes.
- Using a resource-specific field that is not in the selected provider schema.
- Treating nested directories as part of the current module.
- Hand-aligning formatting instead of using `terraform fmt`.

Use `terraform validate` for syntax and static configuration checks after initialization. For language details see [HCL](https://developer.hashicorp.com/terraform/language/syntax/configuration) and [expressions](../02-fundamentals/expressions.md).
