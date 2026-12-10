# `terraform output`

`terraform output` displays root-module outputs recorded in state. Outputs can provide useful values to operators and automation, such as a service identifier or endpoint.

```shell
terraform output
terraform output service_endpoint
terraform output -json
```

To mark an output sensitive and suppress its normal human-readable display, declare `sensitive = true` on the output. This does not encrypt or remove the value from state. JSON output can reveal sensitive values and must be protected accordingly.

Outputs are updated when Terraform applies changes and writes state. If an output is absent, confirm it is declared at the root module and that the state reflects the configuration. Child-module outputs must be forwarded by the root module before this command can display them.

Avoid using shell commands that print all outputs into public logs. For programmatic consumers, request only the required output and control where it is stored. Official reference: [output command](https://developer.hashicorp.com/terraform/cli/commands/output). See [outputs](../02-fundamentals/outputs.md).
