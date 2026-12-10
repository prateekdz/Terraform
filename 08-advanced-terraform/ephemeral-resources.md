# Ephemeral resources and write-only arguments

Terraform's ephemeral values and resources support temporary data that should not be persisted in plan or state. They are useful for short-lived credentials or generated values only when the provider and destination resource support the relevant ephemeral/write-only interfaces. Support varies by Terraform CLI version and provider schema; verify the exact resource documentation before adopting it.

## Conceptual use

```hcl
ephemeral "random_password" "database" {
  length  = 32
  special = true
}

resource "example_database" "primary" {
  name           = "app"
  password_wo    = ephemeral.random_password.database.result
  password_wo_version = 1
}
```

This illustrates the language pattern, not a guarantee that every provider version implements these exact types or argument names. Use only provider-documented ephemeral resources and write-only arguments. A write-only argument commonly needs a companion version/rotation trigger so Terraform knows when to re-send a changed secret despite not retaining the secret itself.

Ephemeral data is scoped to supported contexts and is not a mechanism to hide arbitrary resource attributes. A secret may still be exposed by logs, shell commands, outputs, provisioners, or another persisted argument. Prefer workload identity and managed secret stores where possible; rotate credentials and restrict access to the runner.

## Compatibility and state

Terraform CLI introduced ephemeral resource support in the 1.10 generation; write-only resource arguments depend on both Terraform Core and provider support (introduced in the 1.11 generation). The requested CLI baseline is 1.17.3, but the provider schema remains decisive. Confirm constraints and behavior for every environment before using the feature. Without provider support, a normal sensitive value may still be stored in state.

**Pitfalls:** marking an ordinary argument `sensitive` only redacts display; it does not make it ephemeral. Do not infer persistence behavior from the variable name or plan display—check the provider's write-only documentation.

**References:** [Ephemeral resources](https://developer.hashicorp.com/terraform/language/manage-sensitive-data/ephemeral), [Write-only arguments](https://developer.hashicorp.com/terraform/language/manage-sensitive-data/write-only), [Sensitive data](https://developer.hashicorp.com/terraform/language/state/sensitive-data).
