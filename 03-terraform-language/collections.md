# Collections

Terraform has three collection types: list, set, and map. They hold values of a common element type, but differ in identity and ordering.

```hcl
locals {
  regions = ["us-east-1", "us-west-2"] # list(string)
  features = toset(["api", "worker"])   # set(string)
  ports = {
    http  = 80
    https = 443
  } # map(number)
}
```

- A **list** is ordered and indexed from zero. It can contain duplicates.
- A **set** is unordered and contains unique elements; do not rely on iteration order.
- A **map** is keyed by strings and is appropriate for stable named values.

Use type constraints such as `list(string)` or `map(number)` in module inputs. For heterogeneous fixed structures, use `tuple([...])` or `object({...})` rather than mixing unrelated collection values.

## Conversion and iteration

Functions such as `toset`, `tolist`, and `tomap` convert compatible values. Conversion can discard ordering or duplicates, so be deliberate. Iterate with `for` expressions or `for_each`; `count` is index-oriented. For `for_each`, set elements or map keys must be known during planning.

Collection access includes `list[0]`, `map["key"]`, and safe map lookup with `lookup(map, key, default)`. A missing index or key can fail; guard optional values with appropriate expressions and functions rather than assuming data exists.

## Best practices

Use maps for identity-bearing resources and lists for genuinely ordered sequences. Normalize and validate caller-provided values. Never build instance identity from unstable ordering if addresses must persist.

Official reference: [Complex type constructors](https://developer.hashicorp.com/terraform/language/expressions/type-constraints#collection-types). See [for expressions](for-expressions.md) and [loops](loops.md).
