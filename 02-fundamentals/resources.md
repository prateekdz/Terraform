# Resources

A resource block declares a managed object whose lifecycle Terraform tracks in state. The provider defines the resource type, arguments, computed attributes, and update/replacement behavior.

## Syntax

```hcl
resource "aws_s3_bucket" "logs" {
  bucket = var.bucket_name

  tags = {
    Purpose = "logs"
  }
}
```

The address is `aws_s3_bucket.logs`: resource type plus local name. References to its attributes use expressions such as `aws_s3_bucket.logs.arn`. The example's provider-specific arguments should always be checked against the selected AWS provider version; it intentionally contains no credentials.

Arguments configure the object. Attributes may be settable, computed after creation, or both. Terraform builds dependency edges from references automatically. To create multiple similar instances, use `count` or `for_each`; see [meta-arguments](meta-arguments.md).

## Lifecycle and identity

Terraform associates a configuration address with a remote object through state. Renaming a resource block changes its address; use a `moved` block or supported `terraform state mv` workflow to preserve the binding rather than letting Terraform infer an unrelated destroy/create. Importing an existing object also requires a matching resource configuration.

Providers decide whether a changed argument can be updated or requires replacement. A plan marks replacements explicitly. Review any replacement for downtime, data loss, uniqueness constraints, and dependent resources before applying.

The `lifecycle` meta-argument offers controls such as `create_before_destroy`, `prevent_destroy`, and `ignore_changes`. These alter planning behavior and should express an intentional policy, not conceal unexplained drift. `prevent_destroy` is a safeguard, not a backup.

## Common mistakes

- Declaring an object without a stable, unique name or required provider fields.
- Using a data source when Terraform should own lifecycle, or vice versa.
- Assuming a resource type's behavior from its name instead of checking provider docs.
- Editing state or removing a resource block without understanding the resulting plan.

Official reference: [Resources](https://developer.hashicorp.com/terraform/language/resources). See [dependencies](dependencies.md) and [state](../04-commands-and-workflow/state.md).
