# `terraform console`

`terraform console` starts an interactive prompt for evaluating Terraform expressions in the context of the current configuration and state.

```shell
terraform console
> upper("hello")
"HELLO"
```

It is useful for exploring types, collection transformations, function results, variable values, and references. You can also pipe expressions to it for non-interactive evaluation, but be mindful that results can include sensitive values.

The console does not apply infrastructure changes. However, it may load state and configuration; do not paste sensitive results into shared terminals, logs, or support requests. It generally requires the working directory to be initialized and a valid configuration context.

Example expression:

```hcl
[for name, worker in var.workers : name if worker.enabled]
```

Use the console to understand an expression, not to replace validation or a plan. Provider-dependent attributes can be unknown before apply. Official reference: [console command](https://developer.hashicorp.com/terraform/cli/commands/console). Related: [expressions](../02-fundamentals/expressions.md), [functions](../02-fundamentals/functions.md).
