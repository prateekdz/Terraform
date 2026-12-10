# Terraform Architecture

Terraform consists of the CLI, configuration, providers, modules, state, and remote APIs. Understanding these boundaries helps diagnose plans and design safer workflows.

## Main components

- **CLI:** loads configuration and backend settings, initializes dependencies, builds plans, and coordinates operations.
- **Configuration:** `.tf` files declare required providers, resources, data sources, inputs, outputs, and modules.
- **Providers:** plugins implement resource and data-source schemas and communicate with APIs. Provider credentials should come from secure external mechanisms, not hard-coded configuration.
- **Modules:** reusable collections of Terraform configuration. The root module is the current working directory; child modules are called by `module` blocks.
- **State:** records resource addresses, remote object identifiers, and metadata Terraform needs to plan changes. State can contain sensitive data.
- **Backend:** determines where state is stored and how operations are coordinated. Remote backends can enable collaboration and locking.

## Plan and apply flow

At initialization, Terraform configures the backend and installs providers/modules according to configuration and lock-file constraints. During planning it loads state, evaluates expressions, queries providers as needed, refreshes managed-object observations, and computes a dependency graph. The resulting plan describes actions but is not a transaction: APIs may fail, concurrent changes may occur, and partial operations can leave state requiring recovery.

On apply, Terraform walks the graph respecting dependencies and provider behavior, invokes API operations, then persists updated state. A saved plan is a snapshot of decisions; review its origin, age, and workspace before applying.

```text
configuration + state + provider observations
                    |
                 plan graph
                    |
         reviewed apply operations
                    |
             remote APIs + state
```

## Operational boundaries

Terraform does not continuously reconcile resources in the background. A later plan is how it detects many differences. The provider defines how a field change maps to update, replacement, or no action. Read provider documentation for behavior that matters.

Do not edit state by hand or delete it to "reset" Terraform. Use supported state commands and backups. For more, see [providers](../02-fundamentals/providers.md), [dependencies](../02-fundamentals/dependencies.md), and [state management](../04-commands-and-workflow/state.md).

Official reference: [Terraform internals](https://developer.hashicorp.com/terraform/internals).
