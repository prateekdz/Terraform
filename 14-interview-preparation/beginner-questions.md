# Terraform Beginner Interview Questions

These questions cover the core workflow and HCL concepts. Answers emphasize the current declarative model and the operational limits of validation and state.

> Version baseline: Terraform CLI 1.17.3 checked 2026-12-10. Provider behavior and releases change; verify constraints and official documentation.

## 1. What is Infrastructure as Code?

**Answer:** Infrastructure as Code expresses infrastructure in reviewed, versioned files instead of manual console actions. Terraform compares configuration with provider state and proposes a plan. It improves repeatability and auditability, but the repository is not itself an approval or security boundary.

## 2. What is Terraform?

**Answer:** Terraform is a declarative infrastructure tool that uses HCL and providers to manage infrastructure APIs. Its normal workflow is init, format, validate, plan, and apply. It tracks known objects and their dependencies so later runs can update or destroy them.

## 3. What is HCL?

**Answer:** HCL is HashiCorp Configuration Language. It defines blocks such as resource, variable, output, provider, and module, plus expressions and references. Terraform evaluates the graph rather than executing HCL as a conventional line-by-line script.

## 4. What is a provider?

**Answer:** A provider is a plugin implementing Terraform operations for an API or local system. Declare it under required_providers, constrain its version, and initialize the directory. Provider credentials should come from supported environment variables or workload identity, not source-controlled arguments.

## 5. What is a resource block?

**Answer:** A resource block declares a managed object, for example resource "aws_s3_bucket" "logs" {}. Its type and local name form an address used in plans and state. Provider arguments describe desired values and the provider performs create, update, or delete operations.

## 6. What is a data source?

**Answer:** A data source performs a read-only lookup with an address such as data.aws_region.current. It can discover existing infrastructure or provider metadata. It does not normally manage the looked-up object.

## 7. What is a variable?

**Answer:** A variable accepts external input through a variable block. A good variable has a clear type, description, default where reasonable, and validation. Sensitive metadata masks display values in many places but does not encrypt state.

## 8. What is an output?

**Answer:** An output exposes a selected value after evaluation. Root outputs are shown in the CLI and can be read by automation; module outputs feed parent expressions. Outputs are not secret storage.

## 9. What is a local value?

**Answer:** A local value reduces repeated expressions and gives a name to normalized calculations. It is declared in locals and is not supplied externally. It is useful for tags, suffixes, and intermediate expressions.

## 10. What is terraform init?

**Answer:** terraform init initializes a directory by installing providers and modules and configuring the backend. It can update the dependency lock file and .terraform directory. It does not prove that configuration is valid or that applying is safe.

## 11. What is terraform validate?

**Answer:** terraform validate checks initialized configuration for syntax, type, and internal reference problems. It cannot prove API availability, credential validity, permissions, quotas, or correct cloud semantics.

## 12. What is terraform fmt?

**Answer:** terraform fmt rewrites HCL into canonical formatting. terraform fmt -check -recursive is suitable for CI. Formatting does not validate resource behavior or security.

## 13. What is terraform plan?

**Answer:** terraform plan calculates proposed operations and writes a human-readable or saved plan. Review additions, updates, destructions, replacements, and unknown values. A plan can become stale when infrastructure changes before apply.

## 14. What is terraform apply?

**Answer:** terraform apply executes an approved plan and records successful changes in state. In automation, save a plan, review it, and apply that exact plan with appropriate permissions and concurrency protection.

## 15. What is terraform destroy?

**Answer:** terraform destroy proposes removal of managed objects. It can destroy data and should require an explicit, protected plan review. Back up state and persistent data first.

## 16. What is state?

**Answer:** State maps configuration addresses to provider objects and stores attributes needed for future operations. It can contain secret values and identifiers. Protect it with encryption, locking, least privilege, and recovery procedures.

## 17. What is a dependency graph?

**Answer:** Terraform constructs a graph from references and explicit dependencies. Independent nodes can run concurrently, while referenced objects are ordered correctly. Broad explicit dependencies can unnecessarily serialize operations.

## 18. What is an implicit dependency?

**Answer:** An implicit dependency is established by an expression reference, such as passing a VPC ID into a subnet. Terraform knows one object must be available before the dependent expression is used.

## 19. What is depends_on?

**Answer:** depends_on creates an explicit edge when Terraform cannot infer it. It should be limited to real operational ordering; it does not replace passing typed values or module outputs.

## 20. What is count?

**Answer:** count creates numbered instances addressed with indexes. It is useful for an identical fixed number of objects. Removing the first item can renumber later objects, so name stability may favor for_each.

## 21. What is for_each?

**Answer:** for_each creates instances for a unique set or map of keys. Stable keys keep addresses stable when entries are added or removed. It is often preferred for named subnets, users, or environments.

## 22. What is a module?

**Answer:** A module is a directory of Terraform configuration that can be reused. A child module receives variables and publishes outputs. Pin registry or source revisions for reproducibility and document its contract.

## 23. What is a root module?

**Answer:** The root module is the working directory where Terraform commands run. It usually composes provider, child-module, and root variable and output blocks.

## 24. What is required_providers?

**Answer:** required_providers declares provider source addresses and constraints. It belongs in terraform configuration. Keep constraints compatible with lock-file and upgrade policy.

## 25. What is a provider alias?

**Answer:** A provider alias distinguishes multiple configurations of the same provider, such as regions or accounts. Pass the alias explicitly from a module using provider = aws.replica.

## 26. What is interpolation?

**Answer:** Interpolation is string embedding using ${...}, but in modern Terraform expressions within quotes can normally use interpolation only where string composition is needed. For plain references, write aws_vpc.main.id rather than wrapping it.

## 27. What is an expression?

**Answer:** An expression computes a value from literals, variables, functions, operators, or references. Terraform evaluates expressions within HCL and rejects incompatible types.

## 28. What is a string?

**Answer:** A string is quoted text. Use length, upper, lower, replace, format, and join for transformations when appropriate. Do not concatenate unvalidated cloud names or secrets.

## 29. What is a boolean?

**Answer:** A boolean has true or false values. Use it for feature flags and conditional expressions, but avoid ambiguous string values such as "true" where a real bool is possible.

## 30. What is a list?

**Answer:** A list is an ordered collection indexed from zero. Preserve order with care because changes can affect count and element behavior. Lists convert to set or tuple types under HCL rules.

## 31. What is a set?

**Answer:** A set is an unordered collection of unique values. It is useful with for_each after converting a list via toset(). Key order is not reliable for set-driven operations.

## 32. What is a map?

**Answer:** A map associates string keys with values of a common type. It is ideal for tags or keyed configuration. for_each can consume a map directly.

## 33. What is an object?

**Answer:** An object is a structured value with named attributes and potentially mixed types. Object variables make module APIs easier to validate and document.

## 34. What is null in HCL?

**Answer:** A null value means no value. It is useful to omit optional settings or select defaults, depending on provider support. Do not confuse null with an empty string or false.

## 35. What is a conditional expression?

**Answer:** The condition ? true_val : false_val expression selects one value. It can make both branches types agree. It is evaluated for data type consistency and must not hide large configuration differences.

## 36. How do splat expressions work?

**Answer:** A splat expression collects an attribute across multiple instances, such as aws_instance.web[*].id. It is useful for generated lists, although for comprehensions often provide clearer keyed output.

## 37. What is a for expression?

**Answer:** A for expression transforms a collection, for example [for name in var.names : upper(name)]. It can produce lists or maps and can filter with if.

## 38. What is a resource address?

**Answer:** A resource address identifies an object, for example module.app.aws_instance.web["blue"]. It is used in state, plan, import, and moved blocks. Address syntax changes when collection keys or modules change.

## 39. What is a plan action?

**Answer:** A plan action is create, update, replace, or destroy. Replacement may include forced-new provider behavior. Read the reason and the resource address before approval.

## 40. What is a replace?

**Answer:** A replacement deletes and recreates an object because an argument is immutable or provider logic requires it. Check dependencies and data loss risk. Lifecycle blocks can only modify the creation behavior, not make a provider limitation disappear.

## 41. What is drift?

**Answer:** Drift occurs when real infrastructure differs from state or configuration. Plan refresh detects provider-observed changes, while configuration reconciliation determines the proposed correction.

## 42. What is import?

**Answer:** terraform import associates an existing provider object with a resource address. Modern Terraform also supports import blocks and an optional plan-driven workflow. It does not by itself make existing settings match configuration.

## 43. What is taint?

**Answer:** Old workflows could mark objects tainted. Use `terraform apply -replace=ADDRESS` for a targeted replacement in modern CLI workflows, and verify provider/lifecycle behavior.

## 44. What is terraform console?

**Answer:** terraform console opens an interactive expression evaluator. It is useful to test indexing, functions, and rendered values. Do not treat it as a safe place to expose secrets.

## 45. What is terraform output?

**Answer:** terraform output displays root module outputs. It can select a named output or use -json for automation. Sensitive values may still exist in state.

## 46. What is a backend?

**Answer:** A backend determines how Terraform stores state and performs operations. Local state is not suitable for team production, and remote backends need encryption, locking, access control, and recovery.

## 47. What is locking?

**Answer:** State locking prevents concurrent operations from corrupting state. Supported backends implement locks with tenancy or lease semantics. Always diagnose stale locks before forcing release.

## 48. What is a workspace?

**Answer:** A workspace is a separate state instance for a configuration. It is not a security, environment-policy, or account boundary. Production environments are usually clearer with separate directories or configurations and isolated credentials.

## 49. What is terraform.tfvars?

**Answer:** terraform.tfvars is an automatic variable file in the working directory. Use it for non-secret environment inputs, not credentials or keys. It can be committed only when it contains approved, non-sensitive values.

## 50. What is variable precedence?

**Answer:** Terraform loads defaults, auto-loaded tfvars, explicitly named variable files, environment variables, and command-line -var/-var-file values according to supported precedence. Keep precedence simple and document overrides.
