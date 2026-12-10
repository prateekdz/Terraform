# Installing Terraform

This guide uses Terraform CLI **1.17.3**, checked on 2026-12-10. Install from HashiCorp's official distribution channel or a trusted operating-system package manager, and verify the binary version before using it on a project.

Official instructions: [Install Terraform](https://developer.hashicorp.com/terraform/install). HashiCorp distributes signed packages and checksums; follow the current verification steps for your platform. Avoid downloading binaries from untrusted mirrors.

## Verify the CLI

```shell
terraform version
```

The output includes the CLI version and platform. Providers have separate versions and appear after initialization; see [providers](../02-fundamentals/providers.md).

## Version constraints

Declare a tested CLI compatibility range using the `terraform` block:

```hcl
terraform {
  required_version = ">= 1.17.0, < 2.0.0"
}
```

The lower bound communicates a minimum; the upper bound prevents an unreviewed major-version transition. Adjust it to your actual tested support policy. Provider constraints belong in `required_providers`, and `.terraform.lock.hcl` records selected provider versions and checksums. The lock file does not pin the Terraform CLI itself.

## Workstations and automation

Install the same supported CLI version in local development and CI where practical. Consider a version manager or pinned CI image, but obtain binaries through trusted sources. Keep credentials outside configuration and environment-independent of the installation. Do not copy `.terraform/` between unrelated environments as a substitute for `terraform init`.

## Common installation issues

- **Command not found:** ensure the binary's directory is on `PATH`, then open a fresh shell.
- **Wrong architecture:** install a build matching the operating system and CPU architecture.
- **Provider is missing:** run `terraform init` from the configuration root; CLI installation does not install providers.
- **Version mismatch:** check `required_version` and align the CLI deliberately rather than editing constraints blindly.

Continue with [Terraform workflow](../02-fundamentals/terraform-workflow.md).
