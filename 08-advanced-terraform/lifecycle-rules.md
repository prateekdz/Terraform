# Lifecycle rules

The `lifecycle` meta-argument changes how Terraform plans resource actions. Use it to express a real operational constraint, not to hide recurring drift. Provider schemas and remote API behavior still determine whether a requested replacement is possible.

```hcl
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
    ignore_changes        = [tags["last-reviewed-by"]]
  }
}
```

- `create_before_destroy` attempts to create a replacement before deleting the old object. It can fail where names are unique, capacity is constrained, or dependencies force ordering. It propagates through dependencies when required.
- `prevent_destroy` rejects plans that destroy the resource while the rule remains in configuration. Removing the resource configuration also removes the guard; this is not a permanent deletion lock.
- `ignore_changes` tells Terraform to disregard selected attribute changes during updates. Keep the list narrow and document the external owner; it can conceal meaningful security or availability drift.
- `replace_triggered_by` requests replacement when referenced managed resources/attributes change. It is not a general expression-based trigger.

Lifecycle expressions have restrictions: many lifecycle settings must be known during graph construction and cannot be dynamically generated. Use `precondition` and `postcondition` for assertions about inputs or resource results; failed conditions block the relevant operation, unlike advisory `check` blocks.

**Pitfalls:** `ignore_changes = all` abdicates normal reconciliation. `create_before_destroy` may leave overlapping capacity temporarily and incur extra cost. `prevent_destroy` is a guardrail, not a backup.

**References:** [Resource lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle), [Custom conditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions).
