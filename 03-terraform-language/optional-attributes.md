# Optional Object Attributes

Object type constraints can declare attributes as optional using `optional(type)` or `optional(type, default)`. This lets module inputs accept partial objects while keeping a defined schema.

```hcl
variable "service" {
  type = object({
    name        = string
    size        = optional(string, "small")
    annotations = optional(map(string), {})
  })
}
```

If a caller omits `size`, Terraform uses `"small"`. If `annotations` is omitted, it uses an empty map. An optional attribute without an explicit default becomes `null`. Defaults are applied during type conversion, which helps modules work with consistent values.

## Defaults and null

Use a non-null default when a safe, meaningful default exists. If `null` is intentional, the receiving expression or provider argument must handle it. `nullable = false` on a variable applies to the variable value as a whole; optional object attributes can still have their own behavior.

Nested object types can use optional attributes at multiple levels, but defaults and `null` propagation should be tested for the intended combinations. Keep public object schemas small and documented.

## Common mistakes

- Assuming an omitted optional field is an empty value; without a default it is `null`.
- Relying on provider-specific behavior for null without checking its schema.
- Making every field optional and thereby weakening the module's contract.
- Confusing an optional object attribute with an optional resource (`count`/`for_each`).

Optional object attributes are supported in current Terraform syntax. Official reference: [Optional object type attributes](https://developer.hashicorp.com/terraform/language/expressions/type-constraints#optional-object-type-attributes). Related: [types and values](../02-fundamentals/types-and-values.md).
