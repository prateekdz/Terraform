# Terraform Scenario-Based Interview Questions

For each scenario, explain investigation, safeguards, approval, rollback, and verification.

> Version baseline: Terraform CLI 1.17.3 checked 2026-12-10. Provider behavior and releases change; verify constraints and official documentation.

## 1. A plan wants to replace a database

**Answer:** Stop and inspect the replacement reason, provider diff, and lifecycle settings. Back up data and verify whether the field is provider-forced or avoidable by configuration or state migration. Use a protected maintenance window, test recovery, and apply with `-replace` only for the one instance after explicit approval.

## 2. A teammate removed a module while leaving resources deployed

**Answer:** Do not use a blind destroy. Import or moved blocks can preserve the resources, then change the configuration address consistently. Compare state and provider inventory, save a plan, and test in a non-production copy.

## 3. State is in the wrong AWS account

**Answer:** Stop writes, inventory remote state ownership and encryption, and obtain owner-side authorization. Create a compliant destination backend, back up state, and use a controlled state migration such as `terraform state pull/push` only with matching CLI/provider context.

## 4. A remote state lock is stuck

**Answer:** Confirm no operation is running or queued. Inspect backend lock metadata and process ownership. Release a stale lock only through the documented backend mechanism; forcing a lock can permit concurrent writes.

## 5. A plan says 40 resources will be deleted

**Answer:** Treat it as potentially destructive and reject the first run. Compare the selected workspace/directory, backend, variables, provider account/region, and recent refactor history. Restore the missing configuration or re-import; never approve deletion merely to make validate pass.

## 6. A provider upgrade changes hundreds of resources

**Answer:** Read the provider upgrade guide and changelog, upgrade in a throwaway branch, refresh a plan, and classify structural versus formatting-only differences. Stage an apply or plan-only test before production.

## 7. Credentials expire during apply

**Answer:** Apply may be partially complete. Preserve logs, do not rerun blindly, renew the credential through a short-lived mechanism, refresh and inspect the plan, then continue only if the partial state is understood.

## 8. The team sees frequent drift

**Answer:** Identify out-of-band writers and separate their responsibility. Configure provider refresh, scheduled plans, and event alerts. Remediate approved drift or import it, but do not continuously overwrite another controller.

## 9. CI plans pass but production apply fails

**Answer:** Compare provider versions, credentials, account context, variables, policy constraints, quotas, and environment. Use saved plan artifacts and improve plan/apply separation, but never expose secrets in logs.

## 10. A module update breaks 30 consumers

**Answer:** Read the module changelog and migration examples. Pin new releases, test against a representative consumer, and stage a gradual upgrade. Use moved blocks and compatibility outputs for controlled breaking changes.

## 11. Terraform configures resources in the wrong region

**Answer:** Stop, verify provider alias and region, state backend, and variable precedence. Review before apply and remove credentials from shell history if accidentally logged. Correct aliases and rerun with regional policy checks.

## 12. A variable file from another environment is selected

**Answer:** Make environment identity explicit, validate allowed values, and use separate state/backend configurations. Remove broad tfvars precedence and require CI context to match account and region.

## 13. A plan is approved but a requested IP change is disputed

**Answer:** Revoke or reject the stale plan and inspect live state. Recreate the plan with current variables and provider context. Ensure approval records include account, region, plan hash, and intended changes.

## 14. A Kubernetes provider loses cluster access

**Answer:** Do not destroy state objects or recreate cluster control in a confused dependency. Diagnose credentials and endpoint availability, refresh provider auth, and use a plan that separates cluster lifecycle from workload resources.

## 15. An apply is killed halfway

**Answer:** Retain partial state and logs. Do not immediately destroy. Run a refresh and plan, then reconcile. If a resource operation is ambiguous, inspect the provider/API directly before retry.

## 16. A manual change was made to a firewall

**Answer:** Refresh and plan to expose drift. Decide whether Terraform should become authoritative, whether to update the provider resource, or whether the manual owner should manage the rule. Implement one ownership model.

## 17. A `for_each` key was renamed

**Answer:** Expect destroy/create or address migration according to provider behavior. Use moved blocks when the resource is the same object, and use separate `for` expressions or stable IDs to avoid churn.

## 18. A refactor moved a module without moved blocks

**Answer:** Plan first: addresses may appear as destroy/create. If provider objects should persist, add moved blocks or perform controlled state moves. Avoid a data-loss apply.

## 19. A module output is sensitive

**Answer:** Trace consumers and state/log handling. Mark output sensitive and verify it is not printed in CI or root output. Protect state and CI artifacts and rotate the secret if exposure occurred.

## 20. An unbounded plan shows unknown value churn

**Answer:** Trace unknown values through provider functions or data sources and compare refresh/apply-time evaluation. Reduce implicit dependencies and avoid using apply-only values for stable names or keys.

## 21. A team uses workspaces for production isolation

**Answer:** Explain that workspaces separate state names, not credentials or policy. Introduce account/directory boundaries, separate approvals, and backend isolation.

## 22. A policy engine blocks an apply

**Answer:** Read the policy finding and resource address. Fix design or policy exception scope through governance, never disable the engine. Re-plan and obtain required approval.

## 23. A deletion protection flag is added after creation

**Answer:** Review provider semantics: lifecycle metadata may require a separate update or import. Test whether protection is provider-managed and ensure destroy is protected only at the intended boundary.

## 24. A database restore is required

**Answer:** Coordinate state and external snapshot workflows. Avoid a Terraform destroy of a protected data store. Restore at the provider level or with a documented import/reconciliation process.

## 25. A dependency cycle appears

**Answer:** Find the references causing the cycle and move values out or break the design. A hidden bidirectional `depends_on` or computed attribute is a likely cause.

## 26. A provider has no matching data source

**Answer:** Inventory existing objects and consider import or a provider/API-specific support module. Do not create a parallel script that Terraform cannot reconcile; add a controlled data source/integration only after review.

## 27. A public cloud bucket is exposed

**Answer:** Remove public access according to provider and account guardrails, rotate access if compromised, investigate logs, then update Terraform policy and state. Check public access block and identity policies, not just ACLs.

## 28. A plan will incur large charges

**Answer:** Reject until cost estimates, quotas, account limits, lifecycle duration, and cleanup are reviewed. Use tags and budgets and never approve pay-per-use resources solely from syntax validity.

## 29. A state file must be shared with auditors

**Answer:** Provide protected, read-only backend access or generated evidence rather than sending raw state. State may contain secrets and identifiers.

## 30. A migration is happening with a long maintenance window

**Answer:** Create a pre-change inventory, apply plan, rollback criteria, backup, and post-change verification. Freeze competing controllers and record state and provider versions.
