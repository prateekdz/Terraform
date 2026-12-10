# Meta-Arguments

Meta-arguments are Terraform language constructs that affect how a resource or module is instantiated or operated, rather than being ordinary provider-defined settings.

## Common meta-arguments

- `count`: creates a numbered set of instances (`resource.name[0]`).
- `for_each`: creates instances keyed by map keys or set elements (`resource.name["key"]`).
- `depends_on`: declares an explicit dependency where no reference expresses it.
- `provider`: selects a provider configuration, including an alias.
- `lifecycle`: adjusts lifecycle behavior, such as replacement ordering or drift handling.

```hcl
resource "example_service" "worker" {
  for_each = var.workers

  name = each.key
  size = each.value.size
}
```

The `for_each` collection's keys must be known before Terraform performs remote operations. Keys should be stable and meaningful. Changing a key changes the instance address and may imply destroying one instance and creating another; use a `moved` block when a deliberate address migration is intended.

## `count` or `for_each`?

Use `count` when instances are interchangeable and a numeric index is appropriate. Use `for_each` when instances have stable identities or per-instance configuration. Removing an item from a `count` list can shift indexes and associate existing state with different logical instances.

Use `depends_on` sparingly. Terraform already infers dependencies from resource references; excessive explicit edges can make plans less parallel and harder to interpret. `lifecycle` settings must be understood in the context of provider behavior.

## Caution

`create_before_destroy` may be impossible when names must be unique. `prevent_destroy` can block intentional changes but does not protect data independently. `ignore_changes` can mask drift and should be narrowly scoped.

Official reference: [Meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments). Related: [dependencies](dependencies.md), [resources](resources.md).
