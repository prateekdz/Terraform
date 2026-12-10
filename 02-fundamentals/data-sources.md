# Data Sources

A data source reads information about an object or service without declaring that Terraform owns its lifecycle. The provider implements the lookup and determines when it is evaluated.

## Example

```hcl
data "aws_vpc" "selected" {
  id = var.vpc_id
}

resource "aws_subnet" "app" {
  vpc_id     = data.aws_vpc.selected.id
  cidr_block = var.subnet_cidr
}
```

The data source looks up an existing VPC; the resource declares a subnet managed by this configuration. Its reference creates an implicit dependency where necessary. Check the provider's documentation for lookup filters and exact matching behavior.

## Evaluation and dependencies

Terraform can read a data source during planning when its arguments are known. If an argument depends on a resource that will be created or changed, the read may be deferred until apply, and its values may be unknown in the initial plan. Use data sources for genuinely external or separately owned information, not to read back resources that are already declared here.

Data source results can change between plan and apply, particularly when external systems are mutable. A saved plan records planned decisions but does not freeze the outside world. Review deferred reads and unknown values.

## Common pitfalls

- Using a data source to avoid managing an object that should have a clear Terraform owner.
- Assuming a lookup is unique without ensuring the provider's filters identify exactly the intended object.
- Referencing a data source during planning when its input is not yet known.
- Treating the returned attributes as permanently current; a later run may read different values.

Data sources can reveal account or environment details, so avoid publishing sensitive results in outputs or logs. See [resources](resources.md), [expressions](expressions.md), and the [official data-source reference](https://developer.hashicorp.com/terraform/language/data-sources).
