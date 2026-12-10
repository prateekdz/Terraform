# Importing Existing Resources

Import connects an existing remote object to a Terraform resource address so Terraform can manage it. Import does not normally generate complete resource configuration for you; write configuration that matches the existing object and provider schema, then inspect plans carefully.

## Declarative import block

The preferred repeatable workflow is an `import` block in configuration:

```hcl
import {
  to = example_service.app
  id = "existing-service-id"
}
```

Declare a matching resource block, initialize the provider, and review the plan. Applying an approved plan records the binding in state. Import identifiers are provider-specific; consult the resource documentation. Do not place real secrets or sensitive identifiers in public examples or logs.

## CLI import

The CLI command is also available:

```shell
terraform import example_service.app existing-service-id
```

This legacy imperative workflow updates state for the target address but does not itself write a complete configuration or a normal resource-change plan. It can be useful for one-off imports; prefer import blocks for reviewable, reproducible workflows.

## Best practices

1. Back up state and confirm the correct backend, workspace, account, and provider.
2. Ensure each remote object has one Terraform owner.
3. Write the resource configuration and use the exact provider-specific import ID.
4. Review the post-import plan; reconcile actual settings with configuration before applying changes.
5. Avoid importing the same object at multiple addresses or managing it simultaneously through another tool.

Official reference: [Import existing resources](https://developer.hashicorp.com/terraform/language/import). See [state](state.md) and [resources](../02-fundamentals/resources.md).
