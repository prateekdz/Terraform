# Approval Workflows

Approvals protect deployments, not just merge reviews. Configure merge, environment, and infrastructure policy separately so an authorized approver confirms the exact reviewed change and target.

## Required approval layers

1. **Code review:** approve source, module inputs, and provider configuration.
2. **Plan review:** verify resource additions, replacements, deletions, and policy findings.
3. **Deployment approval:** authorize the protected environment and target workspace.
4. **Change audit:** record commit, approver, plan, provider, and time.

An approver should not be able to change the plan after approval. Promote immutable pipeline artifacts or require a fresh plan in the protected deployment job.

## Policy decision table

| Risk | Rule |
|---|---|
| Create-only, low impact | PR review plus policy checks |
| Update in place | PR review, plan review, environment approval |
| Replace or delete | Two approvals and explicit resource rationale |
| State operation/import/remove | Dedicated change ticket and privileged review |
| Cross-account or production | Protected environment and separate deployment identity |

## Example approval gate

```yaml
deployment:
  environment:
    name: production
  rules:
    - branch: main
    - protected: true
  manualApproval:
    requiredReviewers: ["platform-team"]
```

Adapt syntax to your platform; the security properties matter more than exact YAML.

For GitHub, use protected branches and environment reviewers. For GitLab, use protected environments and manual jobs. For Jenkins, use `input` with submitter restrictions and branch/folder policies. For Azure DevOps, use environment approvals/checks and protected service connections.

## Plan review checklist

- Verify additions do not expose public endpoints unexpectedly.
- Distinguish an in-place update from replacement.
- Check data destruction and deletion actions.
- Confirm the target subscription/account/project.
- Confirm provider and Terraform versions.
- Review state moves, imports, and module upgrades.
- Check policy exceptions and blast radius.
- Ensure no secret appears in plan text.

## Anti-patterns

- Auto-approving merges or deployments.
- Applying the plan in a PR job.
- Approving a plan hash that is not verified before apply.
- Reusing one approver's credentials for the runner.
- Allowing `terraform apply -auto-approve` from an interactive shell in production.
- Granting write credentials to the validation or plan stage.

Reference: [Terraform state](https://developer.hashicorp.com/terraform/language/state), [checkable plan data](https://developer.hashicorp.com/terraform/language/checks), and [Terraform Enterprise policy](https://developer.hashicorp.com/terraform/enterprise/application-administration/general-settings/run).
