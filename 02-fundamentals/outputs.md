# Outputs

An output exposes a value from a module. Root-module outputs are shown by commands such as `terraform output` and can be consumed by automation; child-module outputs form the module's public interface.

```hcl
output "network_id" {
  description = "Identifier of the managed network"
  value       = aws_vpc.app.id
}
```

For a child module, a caller can reference `module.network.network_id`. Outputs may also have `sensitive = true` to suppress display in common CLI output:

```hcl
output "service_endpoint" {
  description = "Service endpoint"
  value       = example_service.app.endpoint
}
```

Do not expose secrets unless a consumer truly needs them. Marking output sensitive changes presentation, not storage: values may still be present in state or saved plans. Access to state and plan files must therefore be restricted even when sensitive outputs are hidden.

## Design and usage

Treat module outputs as a stable API: choose useful names, add descriptions, and avoid returning large or unstable internal structures when a small interface will do. An output can depend on resources and thereby communicate a value to a caller, but it does not replace explicit resource dependencies inside a module.

`terraform output` can display root outputs; `terraform output -json` is useful for scripts but may reveal sensitive data in machine-readable form. Protect captured output and avoid logging it unnecessarily.

## Common mistakes

- Expecting child-module outputs to appear at the root without forwarding them.
- Assuming `sensitive = true` encrypts or removes the value from state.
- Publishing credentials or private addresses in public CI logs.
- Using outputs as an ad hoc inter-state contract without coordinating ownership and versioning.

See [modules](https://developer.hashicorp.com/terraform/language/modules) and [the output command](../04-commands-and-workflow/output.md).
