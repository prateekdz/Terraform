# Terraform Best Practices Checklist

Baseline: Terraform CLI 1.17.3 checked 2026-12-10. Re-check official provider/module documentation before production use.

## Before coding

- [ ] Define the apply boundary and environment ownership.
- [ ] Separate state and credentials between accounts or trust boundaries.
- [ ] Identify cost-bearing resources and expected cleanup.
- [ ] Choose provider/module constraints and review upgrade policy.
- [ ] Define secret handling and retention.

## Configuration

- [ ] Use `required_version` and `required_providers`.
- [ ] Use explicit variable types and descriptions.
- [ ] Validate external inputs.
- [ ] Use stable `for_each` keys instead of address-shifting lists.
- [ ] Prefer implicit references; add `depends_on` only for real hidden dependencies.
- [ ] Keep modules small and their input/output contracts documented.
- [ ] Pin registry modules to approved versions or immutable source revisions.
- [ ] Mark secret outputs sensitive and protect state/logs anyway.
- [ ] Keep credentials outside HCL, tfvars, shell history, and CI logs.

## State and workflow

- [ ] Use encrypted, locked, access-controlled remote state.
- [ ] Disable broad shared state access and separate environments.
- [ ] Commit a dependency lock file only after review.
- [ ] Run `fmt -check`, `validate`, and policy checks.
- [ ] Save and review plans; apply the exact approved plan.
- [ ] Require separate deployment approval for destructive changes.
- [ ] Avoid `-target` except controlled recovery or migration.
- [ ] Back up state and persistent data before risky changes.
- [ ] Test imports and moved blocks in a non-production copy.

## Operations

- [ ] Alert for drift and out-of-band changes.
- [ ] Use lifecycle protections for irreplaceable data.
- [ ] Record account, region, state, provider, plan, and approver.
- [ ] Recover from partial apply by inspecting state and live API, not blind retry.
- [ ] Destroy only after dependencies, retention, and cost cleanup are known.
- [ ] Add tags and cost/budget alerts.

## CI/CD

- [ ] Use read-only plan credentials and separately authorized apply credentials.
- [ ] Prefer short-lived workload identity over static keys.
- [ ] Store plan files and logs with least privilege and redaction.
- [ ] Enforce concurrency so one environment applies once at a time.
- [ ] Run policy checks before human approval.
- [ ] Recreate plans after input/provider/state changes.

Official references:
- [Security practices](https://developer.hashicorp.com/terraform/tutorials/cloud-get-started/cloud-)
- [Module best practices](https://developer.hashicorp.com/terraform/language/modules/develop)
- [State](https://developer.hashicorp.com/terraform/language/state)
- [Terraform Registry](https://registry.terraform.io/)
