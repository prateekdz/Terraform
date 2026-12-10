# Strings and Templates

Terraform strings are quoted with `"..."` or written as heredocs for multiline text. Interpolation evaluates an expression inside a string; template directives add conditional or repeated text generation.

```hcl
locals {
  resource_name = "${var.environment}-api"
  message       = "Deploying ${local.resource_name}"
}
```

For a string that consists of one expression, prefer assigning the expression directly instead of wrapping it in interpolation syntax.

## Heredoc and templates

```hcl
locals {
  policy_text = <<-EOT
    {
      "service": "${var.service_name}"
    }
  EOT
}
```

`<<-` allows Terraform to strip common indentation. Use `templatefile(path, vars)` to render a separate template file with supplied values. Templates support `${...}` interpolation and `%{ if ... }` / `%{ for ... }` directives. Use `jsonencode` or `yamlencode` to generate structured documents instead of manually escaping JSON or YAML inside strings where possible.

## Escaping and whitespace

The sequences `$${` and `%%{` escape interpolation and directive openers in templates. Heredocs preserve line breaks and can introduce unintended trailing whitespace; inspect generated values when whitespace matters. Shell, JSON, YAML, and Terraform each have their own escaping rules—avoid layering them unnecessarily.

Do not use templates to generate `.tf` source dynamically as a substitute for modules or expressions. Keep templates for payloads such as cloud-init, policy documents, or configuration files. Never interpolate secrets into committed template files.

Official reference: [Strings and templates](https://developer.hashicorp.com/terraform/language/expressions/strings). Related: [functions](../02-fundamentals/functions.md), [dynamic blocks](dynamic-blocks.md).
