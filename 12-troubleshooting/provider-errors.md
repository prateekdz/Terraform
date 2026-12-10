# Provider Errors

## Symptom: `Failed to instantiate provider` or plugin incompatible

**Diagnostic**

```bash
terraform version
terraform providers
terraform init -no-color
cat .terraform.lock.hcl
```

Check architecture, provider source, and lock file entry. A provider cannot run if it is built for another OS/CPU or if the binary was corrupted.

**Root causes**

- Missing provider package for the runner platform.
- Provider constraint excludes a locked version.
- Terraform or provider cache is stale.
- Anti-virus or sandbox prevents execution.

**Safe fixes**

- Add required platforms to the lock file.
- Use `terraform init -upgrade` only after reviewing provider release compatibility.
- Delete only `.terraform/` and re-initialize; do not delete remote state or `.terraform.lock.hcl`.
- Use provider registry/mirror URLs approved by the organization.

```bash
terraform providers lock -platform=linux_amd64
terraform init -reconfigure
```

**Prevention**

Pin provider versions and commit lock files. Test runner architecture in CI.

## Symptom: API quota, unsupported argument, or `InvalidParameter`

**Diagnostic**

Use `terraform plan -no-color -detailed-exitcode` and capture the provider request context. Enable provider logs only with redaction:

```bash
TF_LOG=INFO terraform plan -no-color
```

Do not enable debug logs in shared CI unless secrets can be guaranteed absent.

**Root causes**

- Resource attribute is not valid for the provider/API region.
- Provider version is older or newer than the API expectation.
- IAM, quota, service enablement, or organization policy blocks the operation.
- A provider argument uses the wrong provider or alias.

**Safe fixes**

1. Identify the resource address and provider alias.
2. Check provider documentation and API region/project/subscription.
3. Verify cloud quotas and required services separately.
4. Upgrade or downgrade the provider deliberately in a test environment.
5. Apply only after the reviewed plan is recreated.

**Prevention**

Use provider-specific test accounts, pinned versions, and policy checks. Separate provider aliases and target IDs.

Reference: [Terraform provider plugins](https://developer.hashicorp.com/terraform/language/providers), [provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements), [provider locking](https://developer.hashicorp.com/terraform/language/files/dependency-lock).
