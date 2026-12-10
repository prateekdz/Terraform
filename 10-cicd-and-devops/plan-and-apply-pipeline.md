# Plan and Apply Separation

A safe pipeline separates read-only planning, artifact review, approval, and state-changing apply. The plan stage may authenticate, while apply authenticates only after the target commit and artifact have been authorized.

## Pipeline contract

```text
Source change
  -> deterministic init + fmt + validate
  -> read-only plan
  -> policy checks and human review
  -> protected artifact promotion
  -> approval
  -> apply same reviewed commit/artifact
  -> post-apply verification
```

## Plan

```bash
terraform init -input=false -reconfigure -backend-config=env/prod.backend.hcl
terraform validate
terraform plan -input=false -lock=true -out=.artifacts/prod-${GITHUB_SHA}.tfplan
terraform show -no-color .artifacts/prod-${GITHUB_SHA}.tfplan
```

The plan identity should have:

- Read access to configuration and provider schemas.
- Read access to state and state locking.
- No ability to mutate infrastructure.
- No access to apply credentials or production write secrets.

Plan output can expose resource names, IDs, and sensitive values. Keep it in a short-lived artifact with restricted download permissions.

## Approval

Require:

- One or more protected branch reviews.
- An environment or deployment approval.
- Policy pass for the plan.
- A checksum or content-bound artifact ID.
- A clear source SHA and Terraform/provider versions.

Do not accept an approval for a plan that has changed after review. A plan should be tied to configuration and state. If state changed or the source revision changed, produce and review a new plan.

## Apply

```bash
terraform init -input=false -reconfigure -backend-config=env/prod.backend.hcl
terraform apply -input=false -lock=true -lock-timeout=5m "$ARTIFACT_DIR/prod.tfplan"
```

The apply identity should:

- Be granted only to the protected apply environment.
- Use cloud OIDC or workload federation.
- Be able to write only the target infrastructure and remote state.
- Not be available to pull requests or general CI.
- Record identity and commit in audit logs.

Use concurrency/locks at the CI and state levels. Never use `-refresh=false` to bypass a stale-state warning, and never run concurrent applies against one workspace. The plan/apply separation does not remove remote-state drift; after apply, refresh and verify.

Reference: [terraform plan](https://developer.hashicorp.com/terraform/cli/commands/plan), [terraform apply](https://developer.hashicorp.com/terraform/cli/commands/apply), [saved plans](https://developer.hashicorp.com/terraform/cli/commands/plan#out-filename).
