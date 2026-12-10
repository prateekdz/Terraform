# Creating Terraform modules

Create a module around a stable capability and a clear caller contract. Begin with the expected consumers, provider/resource ownership, required inputs, outputs, supported provider versions, and upgrade compatibility. Keep provider credentials and environment selection in the root module or execution environment rather than hard-coding them in the child module.

## Minimal module example

`modules/log_bucket/main.tf`:

```hcl
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}
```

`modules/log_bucket/variables.tf`:

```hcl
variable "bucket_name" {
  type        = string
  description = "Globally unique bucket name."
  nullable    = false

  validation {
    condition     = length(var.bucket_name) >= 3
    error_message = "bucket_name must be at least three characters."
  }
}
```

`modules/log_bucket/outputs.tf`:

```hcl
output "bucket_arn" {
  value       = aws_s3_bucket.this.arn
  description = "ARN of the log bucket."
}
```

Add `terraform` requirements for compatible Terraform and provider versions. Do not declare a provider configuration inside a reusable child module unless the module has a compelling reason; let callers pass provider configurations.

## Validate and maintain

Use `terraform fmt -check`, `terraform validate`, and focused tests with `terraform test` where suitable. Test module behavior and boundary conditions, not just syntax. Document assumptions such as region, account, naming, permissions, and resources that are intentionally not created. For publicly shared modules, maintain semantic versions and compatibility notes.

Prefer explicit, typed inputs with sensible defaults only when the default is safe. Validate cross-input invariants at the module boundary. Outputs are part of the public interface; avoid outputting secrets or unnecessary internal details.

**Pitfalls:** a sample that silently enables broad public access, destructive replacement, or permissive IAM can be copied into production. Secure defaults, least privilege, encryption, and explicit opt-ins are essential. Avoid misleading examples that imply `sensitive` removes values from state.

**References:** [Module development](https://developer.hashicorp.com/terraform/language/modules/develop), [Input variables](https://developer.hashicorp.com/terraform/language/values/variables), [Outputs](https://developer.hashicorp.com/terraform/language/values/outputs), [Terraform tests](https://developer.hashicorp.com/terraform/language/tests).
