# Input Variables

Input variables parameterize a module, separating reusable configuration from environment-specific values. Declare variables in `variable` blocks and reference them with `var.name`.

```hcl
variable "region" {
  description = "Deployment region"
  type        = string
  default     = "us-west-2"
}

variable "subnet_cidrs" {
  description = "Subnet CIDR blocks"
  type        = list(string)
  nullable    = false
}
```

Without a default, Terraform prompts interactively when possible; automation should pass values explicitly. Values can come from `-var`, `-var-file`, `*.auto.tfvars`, environment variables named `TF_VAR_<name>`, or interactive prompts. Use a documented precedence strategy and avoid ambient values that make runs hard to reproduce.

## Type constraints and validation

Specify types (`string`, `number`, `bool`, collections, or object types) to validate inputs and aid callers. Add a `validation` block for domain rules, such as allowed names or ranges. A `sensitive = true` declaration redacts values in selected CLI output, but does not remove them from state, plans, or all provider/API logs.

```hcl
variable "replica_count" {
  type        = number
  description = "Desired replica count"
  validation {
    condition     = var.replica_count >= 1 && var.replica_count <= 5
    error_message = "replica_count must be between 1 and 5."
  }
}
```

## Best practices

- Give public module inputs useful names, descriptions, types, and validation.
- Use defaults only when the default is safe and genuinely sensible.
- Keep secrets out of committed `.tfvars` files; use a secrets system or secure CI inputs.
- Do not assume sensitive marking encrypts values.
- Prefer one explicit, reviewed environment variable file per run over multiple competing sources.

See [types and values](types-and-values.md), [validation rules](../03-terraform-language/validation-rules.md), and [CLI variable options](https://developer.hashicorp.com/terraform/cli/commands/plan#input-variables).
