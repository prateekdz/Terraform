# Dependency Errors

## Symptom: cycle in resource graph

**Recognizable error**

```text
Error: Cycle: resource.a, resource.b
```

**Diagnostic**

```bash
terraform graph
terraform plan -no-color
```

Draw the addresses named in the cycle and inspect references. The graph can include implicit dependencies hidden in attributes and explicit `depends_on`.

**Root causes**

- A resource waits on an output that depends on it.
- `depends_on` has been applied too broadly.
- Provider-generated IDs feed back into configuration.
- Modules pass mutually dependent outputs.

**Safe fix**

Break the cycle by separating immutable inputs, using a pre-existing identifier, or splitting resources across modules/states. Remove unnecessary `depends_on`; implicit references are usually sufficient.

Do not apply a cycle-bypass or randomly change count/for_each values.

**Prevention**

Test module interfaces and keep graph edges directional. Prefer data sources and explicit IDs when independent.

## Symptom: count/for_each object changed or invalid for_each

**Diagnostics**

```bash
terraform validate
terraform plan -no-color
terraform providers schema
```

**Root causes**

- `count` depends on unknown values or the collection is not stable.
- `for_each` uses sensitive, map, set, or object values that are not valid.
- Element keys change due to list indexes or generated names.

**Safe fix**

Use stable keys and known, non-secret values:

```hcl
for_each = tomap({
  app = "payments"
  api = "billing"
})
```

For `count`, only use a known numeric value. Recreate plans after correcting keys. Preview replacements before apply.

**Prevention**

Do not key resources by list index, mutable cloud name, or runtime secret.

## Symptom: provider produced inconsistent result after apply

**Diagnostic**

Keep the resource address and full provider error. Re-run `terraform plan -refresh-only` with read-only credentials, then compare provider state.

**Root causes**

- Provider bug or API eventual consistency.
- Resource modified concurrently.
- Defaulted or normalized provider attributes not declared.
- Failed partial apply left remote state drift.

**Safe fix**

Do not immediately delete state. Check cloud health and provider issue status. Use `terraform plan -refresh-only` to inspect actual state, and add timeouts/retries/lifecycle handling only after review.

**Prevention**

Pin provider versions, avoid concurrent operators, use provider waiters/timeouts, and run post-apply plans.

Reference: [resource dependencies](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on), [count](https://developer.hashicorp.com/terraform/language/meta-arguments/count), [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).
