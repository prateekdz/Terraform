# Validation Rules and Conditions

Terraform supports checks at different points in the configuration lifecycle. Use the narrowest mechanism that expresses the rule and gives a useful error to the right caller.

## Input variable validation

Variable validation checks whether a caller supplied an acceptable input:

```hcl
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test, or prod."
  }
}
```

This is appropriate for input-domain constraints. The condition must be boolean and the error message should explain how to correct the input.

## Preconditions and postconditions

`precondition` and `postcondition` blocks can be used in supported contexts, including resource lifecycle and output blocks. A precondition checks assumptions before an operation; a postcondition checks a result after evaluation. For resource lifecycle conditions, use `self` to inspect the resource's attributes where supported.

```hcl
output "service_name" {
  value = example_service.app.name
  precondition {
    condition     = length(example_service.app.name) > 0
    error_message = "The service name must not be empty."
  }
}
```

## `check` blocks

`check` blocks express ongoing assertions about system health. A failed assertion emits a warning rather than preventing the operation, so do not use a check where a hard safety gate is required. Variable validation and preconditions are better for rejecting invalid inputs or assumptions.

## Best practices

Validate input at the module boundary; put resource-specific invariants near the resource; use checks for monitoring-style assertions. Avoid duplicating one condition in many places. A condition is not a substitute for provider validation, security review, or plan review.

Official references: [Custom conditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions), [variable validation](https://developer.hashicorp.com/terraform/language/values/variables#custom-validation-rules).
