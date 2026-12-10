# Resource Dependencies

Terraform builds a directed dependency graph to determine which operations can run and in what order. A dependent operation runs after the objects it needs are ready; independent work may run concurrently.

## Implicit dependencies

Most dependencies should be expressed through references:

```hcl
resource "example_network" "app" {
  name = "app"
}

resource "example_service" "api" {
  network_id = example_network.app.id
}
```

The reference to `example_network.app.id` tells Terraform that the service depends on the network. A dependency can also arise through variables, locals, module inputs, and data-source arguments.

## Explicit dependencies

Use `depends_on` only when there is a real ordering requirement that is not represented by a value reference—for example, a service must wait for a separate policy attachment even though it does not consume an attribute from that resource.

```hcl
resource "example_service" "api" {
  name       = "api"
  depends_on = [example_policy_attachment.api]
}
```

This is a conceptual provider-specific example. Broad dependencies can cause unnecessary replacement or reduce parallelism. Prefer linking only the exact resource that must precede the operation.

## Cycles and unknowns

A dependency cycle means resources require one another to exist first; Terraform cannot choose an order. Break the cycle by redesigning the interface, separating stages, or using provider-supported references. Do not hide a cycle with arbitrary `depends_on`.

Computed values may remain unknown until apply. For `count` and `for_each`, Terraform needs to know instance identity during planning; using unknown keys often fails. Keep instance keys derived from stable input rather than generated IDs.

Official reference: [Dependencies](https://developer.hashicorp.com/terraform/language/expressions/references#resource-attributes). See [meta-arguments](meta-arguments.md) and [plan](../04-commands-and-workflow/plan.md).
