# Terraform Troubleshooting Interview Questions

These questions use a diagnostic approach: symptom, evidence, likely causes, safe isolation, fix, and prevention.

> Version baseline: Terraform CLI 1.17.3 checked 2026-12-10. Provider behavior and releases change; verify constraints and official documentation.

## 1. terraform init fails because a provider is not found

**Answer:** Check source address, constraints, network/DNS, registry availability, and whether the environment can reach provider mirrors. Verify architecture compatibility and private mirror settings. Do not silently remove a lock or constraint.

## 2. terraform init says inconsistent dependency lock

**Answer:** Read the lock diff and upgrade intent. Provider packages must support each selected architecture/OS or use a reproducible lock policy. Recreate only with approved provider constraints and do not commit unrelated lock changes.

## 3. terraform validate reports undeclared reference

**Answer:** Check resource/data/module address spelling and scope. Variables and locals require the correct namespace; module outputs must exist. Rename or declare the object rather than masking the error.

## 4. A variable is set to the wrong value

**Answer:** Trace all sources and precedence: defaults, .tfvars, -var-file, -var, and TF_VAR_* inputs. Print only non-sensitive values and enforce environment allowlists.

## 5. terraform plan hangs

**Answer:** Check provider API latency, credential retrieval, network proxies, state backend, and running processes. Use provider debug logs carefully because they may reveal secrets.

## 6. A plan shows `known after apply` everywhere

**Answer:** A data/provider operation or reference depends on a not-yet-created value. Provide known stable names or keys and reduce cross-boundary dependencies. Unknown values are normal for computed attributes.

## 7. A provider reports unsupported argument

**Answer:** Verify the provider version and documentation. An argument may belong to a resource version or require a nested block. Upgrade or adapt configuration deliberately.

## 8. A provider reports invalid function for resource

**Answer:** Read the exact provider diagnostic and resource schema. Functions for provider-specific tokenization or lookup must be supported by a provider data source or HCL expression.

## 9. A plan replaces every resource

**Answer:** Inspect diff and addresses. Common causes include changed immutable fields, module names, provider identity, or unstable keys. Stop and test a moved block/refactor.

## 10. A for_each error says duplicate keys

**Answer:** Inspect the original collection and key expression. Use stable unique keys, deduplicate with a comprehension, or validate input.

## 11. A dynamic block loops incorrectly

**Answer:** Verify the for expression, iterator name, collection shape, and nested block schema. Dynamic blocks can hide type or order issues; generated HCL is easier to inspect with a local test.

## 12. State is locked after a crashed apply

**Answer:** Verify backend lock ownership and process state. Once confirmed stale, follow backend-specific unlock procedures. A forced unlock before work stops can corrupt or split state.

## 13. State was restored from a backup

**Answer:** Compare state serial, backup age, provider objects, and concurrent configuration changes. Reconcile with a plan and use an isolated backup test if available.

## 14. State has an orphaned resource

**Answer:** Inventory provider/API manually, identify its owner and address, then import or remove deliberately. Do not `destroy -target` until dependencies and data loss are clear.

## 15. terraform destroy removes shared resources

**Answer:** Cancel if possible and restore state. Review module ownership and dependencies. Shared infrastructure should be separate modules/state or protected with lifecycle and policy.

## 16. Lifecycle prevent_destroy blocks expected replacement

**Answer:** Add or remove the lifecycle setting only by reviewing data risk. Temporary removal in source is possible but can weaken safety; use provider-specific replacement strategies.

## 17. An import reports resource already managed

**Answer:** Find the existing state address and compare configuration. Import must use an address not already present. A state move may be needed for refactoring.

## 18. A moved block does not take effect

**Answer:** Check module address syntax, block position, and CLI version. The old and new addresses must match exact collection keys and providers.

## 19. CI cannot assume an AWS role

**Answer:** Check OIDC/audience/subject conditions, role trust, IAM permissions, account context, and timeouts. Diagnose STS calls without exposing credentials.

## 20. A plan is changed after approval

**Answer:** Reject and recreate/approve the exact saved plan. Re-check variables, state, provider, and account context.
