# Module inputs and outputs

Inputs configure a module; outputs provide its supported results to callers. Together they form the module API. Make interfaces typed, documented, and as small as practical so consumers can upgrade without depending on implementation details.

## Typed inputs and validation

```hcl
variable "subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets."
  nullable    = false

  validation {
    condition     = length(var.subnet_cidrs) > 0
    error_message = "Provide at least one private subnet CIDR."
  }
}

variable "tags" {
  type        = map(string)
  description = "Additional resource tags."
  default     = {}
}
```

Use `nullable = false` when null is not a meaningful value. A default is appropriate only where the behavior is safe and predictable. Use variable validation for constraints that depend on one input; use preconditions or checks for broader invariants.

## Outputs as contracts

```hcl
output "private_subnet_ids" {
  value       = aws_subnet.private[*].id
  description = "IDs of the managed private subnets."
}

output "database_endpoint" {
  value       = aws_db_instance.this.address
  description = "DNS endpoint for clients in the approved network."
  sensitive   = true
}
```

The `sensitive` flag redacts output in normal CLI displays but the value may still be stored in state and plan files. Output only what consumers need. Sensitive values should not be used as a substitute for secure secret distribution.

Avoid outputting whole resource objects as a convenience API: it couples callers to provider schema changes. Prefer stable identifiers and domain-level values. Validate types and behavior with examples/tests when interfaces change.

**Pitfalls:** marking an output sensitive does not encrypt state; a caller with state read access may still access it. Renaming/removing an output can break dependent root configurations. Use deprecation periods or compatibility outputs for shared modules.

**References:** [Input variables](https://developer.hashicorp.com/terraform/language/values/variables), [Output values](https://developer.hashicorp.com/terraform/language/values/outputs), [Custom conditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions).
