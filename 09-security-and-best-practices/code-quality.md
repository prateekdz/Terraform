# Terraform code quality

Code quality makes infrastructure reviewable, repeatable, and safe to modify. A small module and clear interfaces are usually safer than a large environment-specific monolith.

## Formatting and validation

```shell
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test
```

Run `terraform init -backend=false` for local syntax validation only when a backend is unavailable; normal CI should initialize approved providers/backends. `terraform test` behavior and test framework support depend on the installed Terraform release.

## Structure

- Separate networking, platform, application, and data stacks by ownership/blast radius.
- Use variables with types, descriptions, and validation.
- Prefer stable output names and documented breaking changes.
- Keep provider configuration at composition boundaries.
- Add `count`/`for_each` carefully: keys changing can replace resources.
- Use `lifecycle` preconditions and postconditions for invariants.
- Avoid provisioners for routine configuration; prefer instance roles, cloud-init, user data packages, or configuration automation.

```hcl
check "private_database" {
  assert {
    condition     = var.publicly_accessible == false
    error_message = "Database endpoints must remain private."
  }
}
```

## Reviewability

Use descriptive resource names, tags, and modules; keep local names stable; keep secrets out of HCL. Review plans for account, region, replacements, forced updates, IAM trust, public exposure, encryption, retention, and cost.

Set provider/module constraints and commit lock files. Run static analysis and policy tools from a reproducible image or runner. Reproducibility also reduces the chance of a local tool behaving differently from CI.

## Testing

Write focused tests for:

- CIDR ranges and subnet allocation.
- Valid/invalid variable combinations.
- Security-group exposure and encryption.
- IAM trust and scoped passrole.
- Resource addressing and `for_each` keys.
- Replacement-sensitive lifecycle changes.

Use unit tests for HCL/module logic and integration tests in isolated accounts. Integration tests can create billable resources and must have cleanup, budget, and data safeguards.

**Cost and cleanup:** Test suites can provision EC2, RDS, NAT, load balancers, EKS, logs, and storage. Set budgets, TTL, tagging, isolation, and automatic cleanup. Delete test state and artifacts; do not leave resources solely for debugging.

**References:** [Terraform testing](https://developer.hashicorp.com/terraform/language/tests), [Module development](https://developer.hashicorp.com/terraform/language/modules/develop), [Custom validation](https://developer.hashicorp.com/terraform/language/values/variables), [Pre/postconditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions).
