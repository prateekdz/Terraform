# Production CI/CD for Terraform

Production automation must optimize for restricted authority, deterministic evidence, and recoverability. It must also clearly declare what CI can do and what only a human or privileged break-glass process may do.

## Reference architecture

```text
PR pipeline:
  checkout -> fmt -> init (backend=false) -> validate -> read-only plan

Protected main pipeline:
  approve merge -> init -> plan -> policy -> artifact

Production deployment:
  environment approval -> verify SHA/artifact -> OIDC assume write role
  -> init -> apply saved plan -> verify -> audit
```

Use remote state in a locked backend. Separate read and write identities. Pin Terraform and provider versions. Archive lock files and checksums.

## GitHub Actions production example controls

```yaml
permissions:
  contents: read
  id-token: write

concurrency:
  group: terraform-production
  cancel-in-progress: false

jobs:
  plan:
    environment: terraform-plan
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: terraform init -input=false -reconfigure
      - run: terraform plan -input=false -lock=true -out="$RUNNER_TEMP/plan.tfplan"
      - run: sha256sum "$RUNNER_TEMP/plan.tfplan"

  apply:
    needs: plan
    environment: production
    runs-on: ubuntu-latest
    steps:
      - run: terraform init -input=false -reconfigure
      - run: terraform apply -input=false -lock=true "$RUNNER_TEMP/plan.tfplan"
```

The pseudo-example omits artifact transfer; production must explicitly upload/download from protected storage and bind to an immutable SHA. Do not combine plan and apply in PR-triggered jobs.

## Controls

| Control | Implementation |
|---|---|
| Identity | OIDC/workload federation to a scoped role |
| State | remote, encrypted, versioned, locked backend |
| Changes | protected branch and environment approval |
| Concurrency | single queue per workspace/environment |
| Secrets | no static cloud keys; secret scanning |
| Artifacts | short retention, restricted access, checksum |
| Dependencies | lock file committed and integrity verification |
| Drift | scheduled read-only plan and alerting |
| Recovery | tested state backup, module/provider pins |

## Deployment safety

- Apply only from immutable commits and exact plan artifacts.
- Block apply when plan, source, or backend configuration differs from approval.
- Use `-lock-timeout=5m` and never disable locking.
- Do not use `-refresh=false` in production.
- Run post-apply read-only smoke and `terraform plan` checks.
- Add alerts for state unlock, apply failure, and unexpected drift.
- Maintain break-glass runbook with separate credentials and post-use review.

## Hosting distinction

A cloud CI runner is hosting infrastructure for jobs; it is not the provider being managed. Record which cloud/project/region the runner assumes and never infer target scope from the runner location. For AWS, Azure, and GCP, explicit organization/account/project IDs in variables are required to prevent wrong-environment changes.

Reference: [Terraform CLI automation](https://developer.hashicorp.com/terraform/cli/commands), [backends](https://developer.hashicorp.com/terraform/language/settings/backends), [GitHub OIDC](https://docs.github.com/en/actions/security-for-github-actions/security-hardening-your-deployments/about-security-hardening-with-openid-connect).
