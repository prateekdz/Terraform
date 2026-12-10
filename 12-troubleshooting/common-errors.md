# Common Terraform Errors

## Symptom: `Terraform has no command named "..."` or unknown command

**Diagnostic**

```bash
terraform version
terraform -help
terraform [command] -help
```

**Root causes**

- A misspelled command or incorrect Terraform version.
- A wrapper or alias is shadowing Terraform.
- The binary is old and lacks a command or feature.

**Safe fix**

Install or select Terraform CLI 1.17.3 and confirm the resolved executable:

```bash
terraform version
where.exe terraform       # Windows
which terraform           # Linux/macOS
```

Remove the alias or wrapper only after confirming which binary CI and local shells use. Rerun the command with `-help`.

**Prevention**

Pin Terraform in CI, `.terraform-version`, or a version manager and run `terraform init -upgrade` deliberately rather than implicitly.

## Symptom: `Failed to install provider`, checksum, or signature error

**Diagnostic**

```bash
terraform providers
terraform providers lock
terraform init -no-color
```

Check `.terraform.lock.hcl`, network/proxy/DNS, artifact mirror, provider registry access, and machine architecture.

**Root cause**

The lock file has no package for the platform, registry or mirror is unavailable, the package checksum differs, or the provider is blocked by policy.

**Safe fix**

Use the registry or an approved mirror, configure `-platform` entries, and regenerate only reviewed lock changes:

```bash
terraform providers lock -platform=linux_amd64 -platform=windows_amd64
terraform init -reconfigure
```

Do not bypass checksums or disable TLS verification.

**Prevention**

Commit the lock file, cache provider packages, and test upgrades in a branch.

## Symptom: formatting or validation failure

**Diagnostic**

```bash
terraform fmt -check -diff -recursive
terraform validate
```

**Root causes**

- HCL syntax or reference error.
- Provider schema changed.
- Required variable or local/module output missing.

**Safe fix**

Run `terraform fmt -recursive`, inspect the validate JSON if needed, then initialize with a provider mirror. Fix only the reported expression and rerun both commands.

**Prevention**

Run format and validate in PR checks with Terraform 1.17.3.

Reference: [CLI commands](https://developer.hashicorp.com/terraform/cli/commands), [fmt](https://developer.hashicorp.com/terraform/cli/commands/fmt), [validate](https://developer.hashicorp.com/terraform/cli/commands/validate).
