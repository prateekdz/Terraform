# Contributing

Thank you for helping improve this Terraform learning guide. Contributions should
make the material more accurate, safer, and easier to follow.

## Before opening a change

1. Search the official Terraform and provider documentation for version-sensitive
   behavior. Link to the authoritative reference.
2. Keep examples minimal, self-contained, and safe by default. Never include
   credentials, account identifiers, private keys, real state files, or plans
   containing sensitive values.
3. Call out billable resources and include a cleanup procedure for deployable
   examples.
4. Explain deprecated workflows and provide the current alternative rather than
   presenting obsolete syntax as current.

## Local checks

From a Terraform example directory, run:

```shell
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

Initialization may need internet access to download providers. Avoid applying
examples unless you understand the resources, costs, credentials, and cleanup
steps. Do not claim that an example was tested unless you ran the relevant check.

For Markdown changes, verify relative links, code fences, and Mermaid diagrams.
Keep examples aligned with their associated documentation.

## Pull requests

Describe the problem and the specific files changed. Include the Terraform
version, provider versions, and commands actually run. Clearly state any checks
that were not run and why. Keep unrelated formatting or infrastructure changes
out of the same pull request.
