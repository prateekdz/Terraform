# Terraform with GitHub Actions

Use GitHub Actions for pull-request policy, Terraform execution, and environment-gated deployment. The plan runner must never trust pull-request code as if it were a trusted deployment: third-party PR workflows require isolation and must not receive deployment credentials.

## Baseline

- Pin a reviewed Terraform CLI version, for example `hashicorp/setup-terraform@v3` with `terraform_version: "1.17.3"`.
- Select one hosted runner or a pinned private runner per environment.
- Store non-secret environment settings in variables and secrets only in protected jobs.
- Use a remote backend with locking and encryption.
- Give each job only the permissions it needs.

## Recommended workflow

The workflow below runs formatting and static validation for pull requests
without cloud credentials. It plans only from a trusted push to `main`, after
the pull request has passed its required checks. A protected GitHub environment
gates the apply job. This avoids exposing cloud credentials or state to
untrusted fork code. Teams that need a pre-merge cloud plan must design an
isolated, read-only plan role and carefully restrict which pull requests can use
it; never use `pull_request_target` to run contributor-controlled Terraform.

```yaml
name: Terraform

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

concurrency:
  group: terraform-production-${{ github.repository }}
  cancel-in-progress: false

jobs:
  checks:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.3"
      - run: terraform fmt -check -recursive
      - run: terraform init -backend=false
      - run: terraform validate

  plan:
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    env:
      AWS_REGION: ${{ vars.AWS_REGION }}
      TF_IN_AUTOMATION: "1"
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.3"
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.TERRAFORM_PLAN_ROLE_ARN }}
          aws-region: ${{ vars.AWS_REGION }}
      - run: terraform init -input=false
      - run: terraform plan -lock=true -input=false -out="$RUNNER_TEMP/plan.tfplan"
      - run: terraform show -no-color "$RUNNER_TEMP/plan.tfplan" > "$RUNNER_TEMP/plan.txt"
      - uses: actions/upload-artifact@v4
        with:
          name: reviewed-terraform-plan
          path: |
            ${{ runner.temp }}/plan.tfplan
            ${{ runner.temp }}/plan.txt
          retention-days: 1

  apply:
    needs: plan
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: production
    permissions:
      contents: read
      id-token: write
    env:
      TF_IN_AUTOMATION: "1"
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.3"
      - uses: actions/download-artifact@v4
        with:
          name: reviewed-terraform-plan
          path: ${{ runner.temp }}
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.TERRAFORM_APPLY_ROLE_ARN }}
          aws-region: ${{ vars.AWS_REGION }}
      - run: terraform init -input=false
      - run: terraform apply -input=false -lock-timeout=5m "$RUNNER_TEMP/plan.tfplan"
```

Configure the GitHub `production` environment with required reviewers and
branch restrictions. Define `AWS_REGION`, `TERRAFORM_PLAN_ROLE_ARN`, and
`TERRAFORM_APPLY_ROLE_ARN` as repository or environment variables. Configure
AWS IAM OIDC trust policies to pin the repository and the `main` branch or
protected environment. The plan role needs backend state/lock access and only
the read permissions required to refresh resources; the apply role needs
narrowly scoped change permissions. For Azure use workload identity federation;
for GCP use Workload Identity Federation rather than downloaded keys.

## Separate plan and apply

Plans are state-dependent and may contain sensitive values. Store the plan in a
protected, short-lived artifact, not in logs or pull-request text. The example
uses the immutable plan artifact from the same workflow run and applies only
after the protected environment approval. The apply job should:

1. Run only on `main` or an approved release ref.
2. Resolve to the exact reviewed commit and plan artifact.
3. Require a protected environment approval.
4. Re-run `terraform init` and apply only the protected artifact created by that run.
5. Use `terraform apply -input=false -lock-timeout=5m "$plan_file"`.

Never upload a plan to an unprotected artifact and then apply it from a fork or arbitrary branch. GitHub Actions is designed for artifacts, OIDC, environments, and deployment protection; see [GitHub Actions permissions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/automatic-token-authentication), [OIDC](https://docs.github.com/en/actions/security-for-github-actions/security-hardening-your-deployments/about-security-hardening-with-openid-connect), and [environments](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment).

## Security checklist

- Never run `terraform apply -auto-approve` in a pull-request job.
- Do not pass AWS secret keys, Azure client secrets, or GCP keys into shell or environment variables.
- Use code owners and required reviews for environment and provider changes.
- Keep secrets out of `terraform plan` output and state; mark secret-bearing outputs `sensitive = true`.
- Run `terraform providers lock -platform=...` and commit `.terraform.lock.hcl`.
- Pin third-party actions to immutable commit SHAs where policy requires it.

Reference: [Terraform CLI](https://developer.hashicorp.com/terraform/cli), [Terraform GitHub Actions guidance](https://developer.hashicorp.com/terraform/tutorials/automation/github-actions).
