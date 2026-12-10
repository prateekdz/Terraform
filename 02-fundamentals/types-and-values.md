# Types and Values

Terraform expressions evaluate to values of particular types. Type constraints make module interfaces clearer and catch invalid inputs before provider operations begin.

## Primitive and structural types

- Primitive: `string`, `number`, `bool`.
- Collection: `list(T)`, `set(T)`, `map(T)`.
- Structural: `object({ name = string, enabled = bool })`, `tuple([string, number])`.
- Special values: `null` represents absence where the receiving argument permits it; unknown values are not yet available during planning.

```hcl
variable "service" {
  type = object({
    name     = string
    replicas = number
    labels   = optional(map(string), {})
  })
}
```

Optional object attributes are available in current Terraform syntax. An omitted attribute receives its declared default, or `null` if no default was specified. See [optional attributes](../03-terraform-language/optional-attributes.md).

## Conversions and collection distinctions

Terraform can perform some automatic type conversions, but relying on implicit conversion can hide mistakes. Use explicit conversion functions where appropriate and declare precise variable types. A list is ordered and may contain duplicates; a set is unordered and unique; a map is keyed by strings.

Objects have named attributes; tuples have positional elements. A value may be sensitive, which is a marking that affects display rather than encryption. Sensitive values can still be stored in state and plans.

## Null and unknown

`null` generally means omission or absence for an argument, subject to the provider schema. It is not the same as an empty string, zero, or empty collection. Unknown values arise when Terraform cannot know a result until apply, such as a generated remote ID. Do not treat unknown as null.

Prefer well-defined types, validate business constraints, and design `for_each` keys from values known at plan time. Official reference: [Type constraints](https://developer.hashicorp.com/terraform/language/expressions/type-constraints) and [types and values](https://developer.hashicorp.com/terraform/language/expressions/types).
