# Dynamic infrastructure

Use `for_each` for a collection of independently addressable objects and `count` for a simple numeric number of nearly identical objects. Dynamic infrastructure remains declarative: keep keys stable, inputs explicit, and the resulting plan understandable.

```hcl
variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))
}

resource "aws_subnet" "this" {
  for_each          = var.subnets
  vpc_id            = var.vpc_id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  tags = {
    Name = each.key
  }
}
```

The map key becomes part of the Terraform address (`aws_subnet.this["private-a"]`). Renaming a key therefore changes identity unless a `moved` block preserves the address. `for_each` keys must be known before remote operations, and sets used for `for_each` must be known during planning; do not rely on values created only during apply as keys.

Use a `dynamic` block when a provider resource has a repeatable nested block whose count is driven by input data:

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules
  content {
    from_port   = ingress.value.from
    to_port     = ingress.value.to
    protocol    = ingress.value.protocol
    cidr_blocks = ingress.value.cidr_blocks
  }
}
```

Dynamic blocks generate nested configuration blocks, not independent Terraform resources. Prefer explicit blocks when there are only a few fixed cases. Validate rule inputs and default-deny network access rather than generating broad CIDR rules implicitly.

**Pitfalls:** unstable list indexes with `count` can shift addresses and cause replacement. Map key changes are state refactors. Excessively abstract dynamic blocks make plans hard to inspect.

**References:** [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each), [count](https://developer.hashicorp.com/terraform/language/meta-arguments/count), [Dynamic blocks](https://developer.hashicorp.com/terraform/language/expressions/dynamic-blocks), [Moved blocks](https://developer.hashicorp.com/terraform/language/moved).
