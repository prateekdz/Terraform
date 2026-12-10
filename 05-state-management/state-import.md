# Importing resources into state

Import associates an existing remote object with a Terraform resource address; it does not create that object or automatically generate a complete, safe configuration. Choose a single owner and make configuration accurately describe the imported object before applying changes.

## Declarative import blocks

An `import` block is reviewed as part of a plan and is suitable for repeatable onboarding:

```hcl
resource "aws_s3_bucket" "logs" {
  bucket = "acme-prod-logs"
}

import {
  to = aws_s3_bucket.logs
  id = "acme-prod-logs"
}
```

Run `terraform plan`, review both the import action and any proposed updates, then apply intentionally. Provider import identifiers vary by resource. Import blocks can be kept in configuration to document the operation; after successful import they are generally no longer needed for routine plans and can be removed once the state binding is established.

## CLI import

The imperative command is useful for targeted, one-off association:

```shell
terraform import aws_s3_bucket.logs acme-prod-logs
terraform plan
```

CLI `terraform import` writes the binding to the selected state but does not author the resource configuration. Confirm the selected backend, workspace, provider credentials, and exact address first. Use `terraform state show` to inspect imported attributes, then complete the resource configuration and review a plan. Do not import an object already managed in another state.

## Choosing and validating

Prefer import blocks when the change should be reviewable and repeatable in version control; CLI import is an operational state command that can be useful for an isolated migration. Neither approach is a substitute for deciding ownership, dependency boundaries, or correct resource arguments.

**Pitfalls:** wrong import IDs or provider aliases can associate the wrong object or fail. An incomplete configuration may show a destructive replacement or deletion immediately after import. Stop and reconcile configuration before applying. State may reveal sensitive attributes; protect command output and saved plans.

**References:** [Import blocks](https://developer.hashicorp.com/terraform/language/import), [CLI import](https://developer.hashicorp.com/terraform/cli/commands/import), [State show](https://developer.hashicorp.com/terraform/cli/commands/state/show).
