# Terraform templates

Templates generate text from Terraform values. For file-based templates, use `templatefile(path, vars)`; the file must exist at the beginning of the run and its path must be known before apply. Terraform does not treat a generated file as a dependency that waits for infrastructure.

`userdata.tftpl`:

```text
#!/bin/bash
set -euo pipefail
echo '${environment}' > /etc/app-environment
```

`main.tf`:

```hcl
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type
  user_data     = templatefile("${path.module}/userdata.tftpl", {
    environment = var.environment
  })
}
```

Use `${...}` in the template for interpolation; escape literal Terraform-style interpolation when the target language needs it. Keep template variables explicit and small, and encode structured data with `jsonencode` rather than manually assembling JSON. Use `yamlencode` where YAML is required.

Templates often become instance user data, cloud-init, policy documents, or configuration files. Validate rendered output and avoid inserting untrusted values into shell commands or policy syntax without appropriate escaping. Never put long-lived credentials into templates: rendered values can appear in plans, provider arguments, logs, or state. Prefer instance roles and managed secret retrieval.

**Pitfalls:** `templatefile` cannot read a file created by a resource during the same apply. Unescaped quotes, newlines, or shell metacharacters can break generated configuration. Avoid complex logic in templates; construct structured values in HCL and encode them.

**References:** [templatefile](https://developer.hashicorp.com/terraform/language/functions/templatefile), [String templates](https://developer.hashicorp.com/terraform/language/expressions/strings#string-templates), [JSON encode](https://developer.hashicorp.com/terraform/language/functions/jsonencode).
