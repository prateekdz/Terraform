# Terraform Intermediate Interview Questions

These questions test state safety, module design, refactoring, lifecycle control, validation, and operational review.

> Version baseline: Terraform CLI 1.17.3 checked 2026-12-10. Provider behavior and releases change; verify constraints and official documentation.

## 1. How should you version provider constraints?

**Answer:** How should you version provider constraints requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 2. How do you safely upgrade providers?

**Answer:** How do you safely upgrade providers requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 3. When should you use a remote backend?

**Answer:** When should you use a remote backend requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 4. How do you configure S3-compatible state securely?

**Answer:** How do you configure S3-compatible state securely requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 5. How do you prevent concurrent state writes?

**Answer:** How do you prevent concurrent state writes requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 6. How should workspaces be used?

**Answer:** How should workspaces be used requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 7. How do you separate environments?

**Answer:** How do you separate environments requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 8. How do you manage state-sensitive values?

**Answer:** How do you manage state-sensitive values requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 9. How do you use a module source safely?

**Answer:** How do you use a module source safely requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 10. How do you define module input contracts?

**Answer:** How do you define module input contracts requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 11. How do you expose module outputs?

**Answer:** How do you expose module outputs requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 12. How do you pass an aliased provider into a module?

**Answer:** How do you pass an aliased provider into a module requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 13. How do you implement optional module arguments?

**Answer:** How do you implement optional module arguments requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 14. How do you validate module variables?

**Answer:** How do you validate module variables requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 15. How do you test a module locally?

**Answer:** How do you test a module locally requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 16. How do you use check blocks?

**Answer:** How do you use check blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 17. How do you use precondition blocks?

**Answer:** How do you use precondition blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 18. How do you use postcondition blocks?

**Answer:** How do you use postcondition blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 19. What are data source dependencies?

**Answer:** What are data source dependencies requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 20. How does refresh-only mode differ?

**Answer:** How does refresh-only mode differ requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 21. How do you use -target safely?

**Answer:** How do you use -target safely requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 22. How do you read a plan file?

**Answer:** How do you read a plan file requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 23. How do you prevent accidental destruction?

**Answer:** How do you prevent accidental destruction requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 24. How do you create a replacement safely?

**Answer:** How do you create a replacement safely requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 25. How do you use lifecycle create_before_destroy?

**Answer:** How do you use lifecycle create_before_destroy requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 26. How do you use lifecycle ignore_changes?

**Answer:** How do you use lifecycle ignore_changes requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 27. How do you use lifecycle prevent_destroy?

**Answer:** How do you use lifecycle prevent_destroy requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 28. How do you use lifecycle replace_triggered_by?

**Answer:** How do you use lifecycle replace_triggered_by requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 29. How do you migrate a resource address?

**Answer:** How do you migrate a resource address requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 30. How do you use import blocks?

**Answer:** How do you use import blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 31. How do you import and converge existing infrastructure?

**Answer:** How do you import and converge existing infrastructure requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 32. How do you handle moved blocks across module releases?

**Answer:** How do you handle moved blocks across module releases requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 33. How do you refactor count to for_each?

**Answer:** How do you refactor count to for_each requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 34. How do you produce stable for_each keys?

**Answer:** How do you produce stable for_each keys requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 35. How do you handle unknown values?

**Answer:** How do you handle unknown values requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 36. How do you use type constraints?

**Answer:** How do you use type constraints requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 37. How do you write useful variable validation?

**Answer:** How do you write useful variable validation requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 38. How do you handle sensitive variables?

**Answer:** How do you handle sensitive variables requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 39. How do you avoid exposing secrets in logs?

**Answer:** How do you avoid exposing secrets in logs requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 40. How do you structure tags consistently?

**Answer:** How do you structure tags consistently requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 41. How do you use dynamic blocks?

**Answer:** How do you use dynamic blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 42. How do you choose dynamic blocks versus repeated blocks?

**Answer:** How do you choose dynamic blocks versus repeated blocks requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 43. How do you use try?

**Answer:** How do you use try requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 44. How do you use can?

**Answer:** How do you use can requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 45. How do you use for expressions for maps?

**Answer:** How do you use for expressions for maps requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 46. How do you flatten nested collections?

**Answer:** How do you flatten nested collections requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 47. How do you manage secrets in state?

**Answer:** How do you manage secrets in state requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 48. How do you split large state configurations?

**Answer:** How do you split large state configurations requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 49. How do you recover from drift?

**Answer:** How do you recover from drift requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.

## 50. How do you calculate infrastructure cost before apply?

**Answer:** How do you calculate infrastructure cost before apply requires a deliberate, reviewable configuration and state strategy. Prefer explicit typed interfaces, stable keys and addresses, constrained provider/module sources, and protected remote state. Validate locally, inspect a saved plan, and account for unknown values, replacement, secrets, team concurrency, and rollback before applying. Verify provider-specific semantics in the pinned release documentation rather than relying on HCL intuition.
