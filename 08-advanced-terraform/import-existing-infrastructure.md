# Import existing infrastructure

Bring an existing object under Terraform management by first deciding which configuration and state will own it. Import creates a state binding, not infrastructure and not a complete configuration. Never bind one remote object to multiple Terraform addresses or independent states.

## Reviewable import block

```hcl
resource "aws_s3_bucket" "archive" {
  bucket = var.bucket_name
}

import {
  to = aws_s3_bucket.archive
  id = "acme-archive-prod"
}
```

Declare the resource and an import block, run `terraform plan`, and review the proposed import and all subsequent updates. Apply only after the plan matches the intended object and ownership. Import IDs are provider-specific; consult the resource's provider documentation. Remove the import block after the binding is established unless retaining it serves a deliberate operational purpose.

The CLI alternative is:

```shell
terraform import aws_s3_bucket.archive acme-archive-prod
terraform state show aws_s3_bucket.archive
terraform plan
```

CLI import updates selected state but does not create HCL. Complete configuration from inspected attributes and provider docs, then reconcile any planned changes. Use import blocks for code-reviewed/repeatable onboarding; use CLI import for an explicit one-off state operation. Neither is equivalent to `terraform state mv`, which changes an existing address binding.

For larger inventories, import in small batches, verify account/region/provider alias, and avoid generated configuration as a substitute for review. Protect state and plan output.

**Pitfalls:** incomplete HCL can propose replacement or deletion immediately after import. A wrong ID or workspace can bind the wrong object. Stop, correct configuration, and re-plan before applying.

**References:** [Import blocks](https://developer.hashicorp.com/terraform/language/import), [CLI import](https://developer.hashicorp.com/terraform/cli/commands/import), [State show](https://developer.hashicorp.com/terraform/cli/commands/state/show).
