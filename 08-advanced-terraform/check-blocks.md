# Check blocks

A `check` block defines an assertion that Terraform evaluates as part of operations. It is intended for ongoing validation or monitoring assertions, not a hard gate for a critical invariant. A failed check emits a warning and does not by itself block plan or apply. Use variable validation, preconditions, or postconditions when an invalid value or result must stop the operation.

```hcl
data "aws_region" "current" {}

check "expected_region" {
  assert {
    condition     = data.aws_region.current.name == var.expected_region
    error_message = "The provider is not configured for the expected region."
  }
}
```

Checks can reference data sources, resources, and outputs as supported by their scope. A check may be deferred until apply if its inputs are unknown during planning. This makes checks useful for assertions that are observable only after creation, but inappropriate as the only defense for access control, destructive operations, or required input correctness.

For blocking constraints, use a variable validation for a single input, a `precondition` for an operation's assumptions, or a `postcondition` for a resource result. Protect error messages and output values from revealing secrets.

**Pitfalls:** a warning is not enforcement; do not rely on a failed check to prevent a deployment. Checks can be unknown or deferred during plan and may not detect every external condition. CI should separately enforce policy and approval requirements.

**References:** [Check blocks](https://developer.hashicorp.com/terraform/language/checks), [Custom conditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions), [Preconditions and postconditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions#preconditions-and-postconditions).
