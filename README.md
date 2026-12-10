# Terraform Complete Guide

A practical, security-conscious path from your first Terraform configuration to
reusable modules, state management, cloud infrastructure, CI/CD, and production
operations. The guide combines concise explanations with examples and ten
progressively more realistic projects.

> **Version baseline checked 2026-12-10:** Terraform CLI **1.17.3** from the
> [official installer](https://developer.hashicorp.com/terraform/install), and
> AWS provider **6.75.0** from the [Terraform Registry API](https://registry.terraform.io/v1/providers/hashicorp/aws).
> Examples accept Terraform `>= 1.10.0, < 2.0.0` and AWS provider `~> 6.0`
> unless a page states otherwise. Re-check the official release pages before
> production use; versions change.

## What this guide teaches

Terraform is an infrastructure-as-code tool: you describe desired infrastructure
in HCL, review a proposed change, and let Terraform reconcile tracked resources
through provider APIs. The guide explains the configuration language, planning
and apply workflow, state, modules, security, cloud providers, testing,
troubleshooting, and delivery pipelines. It emphasizes reviewable changes,
least-privilege access, protected state, and explicit cost/cleanup planning.

### Learning outcomes

- Read and write Terraform configurations with typed inputs, outputs, locals,
  expressions, data sources, and provider constraints.
- Understand plans, dependency graphs, resource addresses, drift, state, and
  safe refactoring/import workflows.
- Build and consume reusable modules; separate environments and credentials
  without relying on workspaces as an access-control boundary.
- Secure cloud authentication, state, secrets, CI/CD, and provider/module supply
  chains.
- Validate, test, review, deploy, troubleshoot, and destroy infrastructure
  deliberately.

### Who this is for

Beginners learning infrastructure as code, developers moving infrastructure
changes into version control, and DevOps, platform, cloud, SRE, and
infrastructure engineers who need a reliable reference. No Terraform experience
is assumed. Cloud examples require a separate cloud account and may incur
charges.

## Prerequisites and installation

Install Terraform and Git. Cloud chapters additionally require the corresponding
provider CLI and an account with deliberately scoped permissions. Never put
credentials in `.tf` files, `.tfvars`, command history, or source control.

| Platform | Recommended installation | Verify |
|---|---|---|
| Windows | Download the Windows AMD64/ARM64 archive from the [official installer](https://developer.hashicorp.com/terraform/install), extract `terraform.exe`, and add its folder to `PATH`. | `terraform version` |
| macOS | `brew tap hashicorp/tap` then `brew install hashicorp/tap/terraform`. | `terraform version` |
| Ubuntu/Debian | Use HashiCorp's [official APT instructions](https://developer.hashicorp.com/terraform/install#linux), shown below. | `terraform version` |

Use the official [Terraform installation page](https://developer.hashicorp.com/terraform/install)
for current commands, checksums, and signatures. Do not download executables
from untrusted mirrors.

For Ubuntu/Debian, the official repository setup and install sequence is:

```shell
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

## Repository structure

```text
01-introduction/               Concepts, comparisons, installation
02-fundamentals/               Terraform workflow and core building blocks
03-terraform-language/         HCL syntax, types, expressions, validation
04-commands-and-workflow/      CLI commands with safe usage patterns
05-state-management/           State, backends, locking, security, recovery
06-modules/                    Reusable module design and composition
07-aws-terraform/              AWS resource and architecture guides
08-advanced-terraform/         Refactoring, tests, environments, advanced features
09-security-and-best-practices/ Credentials, state, policy, compliance
10-cicd-and-devops/            CI providers, reviews, approvals, production flow
11-multi-cloud/                Azure, GCP, Kubernetes, Docker
12-troubleshooting/            Diagnostics and recovery scenarios
13-real-world-projects/        Ten end-to-end practical projects
14-interview-preparation/      Role-oriented Q&A and exercises
15-cheatsheets/                CLI, HCL, provider, and quality references
examples/                      Small focused runnable examples
modules/vpc/                   Root example's reusable VPC module
```

## Beginner-to-professional learning path

1. **Orient yourself:** learn what Terraform manages and how declarative
   configuration differs from imperative scripts.
2. **Learn HCL:** practice providers, resources, variables, outputs, expressions,
   types, and dependencies.
3. **Use the workflow:** run `init`, `fmt`, `validate`, `plan`, inspect the plan,
   and only then deliberately `apply`.
4. **Protect state:** understand state contents, locking, encryption, recovery,
   remote backends, imports, and safe refactoring.
5. **Compose modules:** define stable inputs/outputs, version modules, and test
   module behavior.
6. **Build safely:** follow cloud-specific examples, least privilege, secure
   defaults, cost warnings, and destroy procedures.
7. **Automate responsibly:** require trusted plan review, protected approvals,
   short-lived CI credentials, and deployment concurrency controls.
8. **Practice and assess:** complete projects, troubleshooting exercises, and
   interview questions; re-check current provider documentation.

## Quick start

The repository root is a small AWS VPC module example. From the repository
directory, inspect the configuration and run the local checks:

```shell
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

`plan` may contact AWS and requires valid credentials; it does not create the
resources. Read the plan and verify the account, region, addresses, and cost
implications before choosing to apply. A VPC and subnet are generally not
metered like NAT gateways or compute, but account-specific charges and related
resources still require review.

```shell
terraform apply
terraform output
terraform destroy
```

Apply and destroy are intentionally not automatic. `destroy` removes managed
resources and may be irreversible; inspect its plan and ensure data is backed
up before confirming. The root example's default region is `us-east-2`; its
`terraform.tfvars` overrides the CIDRs and project name. Use your own isolated
learning account and follow [AWS credential guidance](09-security-and-best-practices/credential-management.md).

## Core workflow

```mermaid
flowchart LR
  A[Edit HCL] --> B[terraform fmt]
  B --> C[terraform init]
  C --> D[terraform validate]
  D --> E[terraform plan]
  E --> F{Review changes and cost}
  F -->|Approved| G[terraform apply]
  F -->|Revise| A
  G --> H[Verify outputs and cloud state]
  H --> I[Back up data, then plan destroy when appropriate]
```

`init` installs providers/modules and configures the backend; `plan` compares
configuration, state, and remote objects; `apply` executes an approved plan.
Terraform state maps configuration addresses to remote objects and can contain
secrets even when values are marked sensitive. Protect it like production data.
See the [workflow guide](02-fundamentals/terraform-workflow.md) and
[state security guide](05-state-management/state-security.md).

## Repository map and detailed contents

All guides are linked below; each project link opens its instructions, source
layout, deployment/validation steps, cost notes, and cleanup guidance.

### 01 — Introduction

- [What is Terraform?](01-introduction/what-is-terraform.md)
- [Infrastructure as Code](01-introduction/infrastructure-as-code.md)
- [Terraform vs Ansible](01-introduction/terraform-vs-ansible.md)
- [Terraform vs CloudFormation](01-introduction/terraform-vs-cloudformation.md)
- [Terraform architecture](01-introduction/terraform-architecture.md)
- [Installation](01-introduction/terraform-installation.md)

### 02 — Fundamentals

- [Workflow](02-fundamentals/terraform-workflow.md)
- [Providers](02-fundamentals/providers.md)
- [Resources](02-fundamentals/resources.md)
- [Data sources](02-fundamentals/data-sources.md)
- [Input variables](02-fundamentals/variables.md)
- [Outputs](02-fundamentals/outputs.md)
- [Locals](02-fundamentals/locals.md)
- [Expressions](02-fundamentals/expressions.md)
- [Functions](02-fundamentals/functions.md)
- [Meta-arguments](02-fundamentals/meta-arguments.md)
- [Dependencies](02-fundamentals/dependencies.md)
- [Terraform blocks](02-fundamentals/terraform-blocks.md)
- [Types and values](02-fundamentals/types-and-values.md)

### 03 — Terraform language

- [HCL syntax](03-terraform-language/hcl-syntax.md)
- [Strings and templates](03-terraform-language/strings-and-templates.md)
- [Collections](03-terraform-language/collections.md)
- [Conditionals](03-terraform-language/conditionals.md)
- [Loops](03-terraform-language/loops.md)
- [Dynamic blocks](03-terraform-language/dynamic-blocks.md)
- [For expressions](03-terraform-language/for-expressions.md)
- [Splat expressions](03-terraform-language/splat-expressions.md)
- [Optional attributes](03-terraform-language/optional-attributes.md)
- [Validation rules](03-terraform-language/validation-rules.md)

### 04 — Commands and workflow

- [init](04-commands-and-workflow/init.md) · [fmt](04-commands-and-workflow/fmt.md) ·
  [validate](04-commands-and-workflow/validate.md) · [plan](04-commands-and-workflow/plan.md)
- [apply](04-commands-and-workflow/apply.md) · [destroy](04-commands-and-workflow/destroy.md) ·
  [show](04-commands-and-workflow/show.md) · [output](04-commands-and-workflow/output.md)
- [state](04-commands-and-workflow/state.md) · [import](04-commands-and-workflow/import.md) ·
  [taint and replacement](04-commands-and-workflow/taint-and-replacement.md)
- [workspaces](04-commands-and-workflow/workspace.md) ·
  [console](04-commands-and-workflow/console.md) ·
  [CLI reference](04-commands-and-workflow/cli-reference.md)

### 05 — State management

- [Terraform state](05-state-management/terraform-state.md)
- [Local state](05-state-management/local-state.md)
- [Remote state](05-state-management/remote-state.md)
- [State locking](05-state-management/state-locking.md)
- [State migration](05-state-management/state-migration.md)
- [State import](05-state-management/state-import.md)
- [State recovery](05-state-management/state-recovery.md)
- [State security](05-state-management/state-security.md)
- [State best practices](05-state-management/state-best-practices.md)

### 06 — Modules

- [Module basics](06-modules/module-basics.md)
- [Creating modules](06-modules/creating-modules.md)
- [Module structure](06-modules/module-structure.md)
- [Module inputs and outputs](06-modules/module-inputs-outputs.md)
- [Module versioning](06-modules/module-versioning.md)
- [Public modules](06-modules/public-modules.md)
- [Private modules](06-modules/private-modules.md)
- [Module composition](06-modules/module-composition.md)
- [Reusable architecture](06-modules/reusable-architecture.md)

### 07 — AWS with Terraform

- [AWS provider](07-aws-terraform/aws-provider.md) · [IAM](07-aws-terraform/iam.md) ·
  [VPC](07-aws-terraform/vpc.md) · [Subnets](07-aws-terraform/subnets.md)
- [Route tables](07-aws-terraform/route-tables.md) ·
  [Internet Gateway](07-aws-terraform/internet-gateway.md) ·
  [NAT Gateway](07-aws-terraform/nat-gateway.md)
- [Security groups](07-aws-terraform/security-groups.md) ·
  [EC2](07-aws-terraform/ec2.md) · [S3](07-aws-terraform/s3.md) ·
  [RDS](07-aws-terraform/rds.md)
- [Load balancers](07-aws-terraform/load-balancers.md) ·
  [Auto Scaling](07-aws-terraform/autoscaling.md) ·
  [EKS](07-aws-terraform/eks.md)
- [Route 53](07-aws-terraform/route53.md) ·
  [CloudWatch](07-aws-terraform/cloudwatch.md) ·
  [Production architecture](07-aws-terraform/production-architecture.md)

### 08 — Advanced Terraform

- [Lifecycle rules](08-advanced-terraform/lifecycle-rules.md) ·
  [Provisioners](08-advanced-terraform/provisioners.md) ·
  [Terraform functions](08-advanced-terraform/terraform-functions.md)
- [Templates](08-advanced-terraform/terraform-templates.md) ·
  [Dynamic infrastructure](08-advanced-terraform/dynamic-infrastructure.md) ·
  [Dependency management](08-advanced-terraform/dependency-management.md)
- [Cross-account deployment](08-advanced-terraform/cross-account-deployment.md) ·
  [Multi-region deployment](08-advanced-terraform/multi-region-deployment.md) ·
  [Multi-environment design](08-advanced-terraform/multi-environment.md)
- [Drift detection](08-advanced-terraform/drift-detection.md) ·
  [Import existing infrastructure](08-advanced-terraform/import-existing-infrastructure.md) ·
  [Moved blocks](08-advanced-terraform/moved-blocks.md)
- [Check blocks](08-advanced-terraform/check-blocks.md) ·
  [Terraform tests](08-advanced-terraform/terraform-tests.md) ·
  [Ephemeral resources](08-advanced-terraform/ephemeral-resources.md)

### 09 — Security and best practices

- [Secrets management](09-security-and-best-practices/secrets-management.md) ·
  [IAM least privilege](09-security-and-best-practices/iam-least-privilege.md) ·
  [Credential management](09-security-and-best-practices/credential-management.md)
- [Sensitive data](09-security-and-best-practices/sensitive-data.md) ·
  [Encryption](09-security-and-best-practices/encryption.md) ·
  [Policy as code](09-security-and-best-practices/policy-as-code.md)
- [Terraform security](09-security-and-best-practices/terraform-security.md) ·
  [Code quality](09-security-and-best-practices/code-quality.md) ·
  [Compliance](09-security-and-best-practices/compliance.md)
- [Production best practices](09-security-and-best-practices/production-best-practices.md)

### 10 — CI/CD and DevOps

- [GitHub Actions](10-cicd-and-devops/terraform-github-actions.md) ·
  [Jenkins](10-cicd-and-devops/terraform-jenkins.md) ·
  [GitLab CI](10-cicd-and-devops/terraform-gitlab-ci.md)
- [Azure DevOps](10-cicd-and-devops/terraform-azure-devops.md) ·
  [Automated testing](10-cicd-and-devops/terraform-automated-testing.md) ·
  [Plan and apply pipeline](10-cicd-and-devops/plan-and-apply-pipeline.md)
- [Approval workflows](10-cicd-and-devops/approval-workflows.md) ·
  [Production CI/CD](10-cicd-and-devops/production-cicd.md)

### 11 — Multi-cloud

- [Azure](11-multi-cloud/terraform-azure.md) ·
  [Google Cloud](11-multi-cloud/terraform-gcp.md) ·
  [Kubernetes](11-multi-cloud/terraform-kubernetes.md) ·
  [Docker](11-multi-cloud/terraform-docker.md) ·
  [Multi-cloud architecture](11-multi-cloud/multi-cloud-architecture.md)

### 12 — Troubleshooting

- [Common errors](12-troubleshooting/common-errors.md) ·
  [Provider errors](12-troubleshooting/provider-errors.md) ·
  [State errors](12-troubleshooting/state-errors.md)
- [Dependency errors](12-troubleshooting/dependency-errors.md) ·
  [Authentication errors](12-troubleshooting/authentication-errors.md) ·
  [Debugging](12-troubleshooting/debugging.md) ·
  [Recovery scenarios](12-troubleshooting/recovery-scenarios.md)

### 13 — Ten real-world projects

1. [First EC2 instance](13-real-world-projects/project-01-first-ec2/README.md)
2. [Secure S3 bucket and static site](13-real-world-projects/project-02-s3-static-website/README.md)
3. [Custom VPC](13-real-world-projects/project-03-custom-vpc/README.md)
4. [Three-tier architecture](13-real-world-projects/project-04-three-tier-architecture/README.md)
5. [Remote state and locking](13-real-world-projects/project-05-remote-state/README.md)
6. [Reusable modules](13-real-world-projects/project-06-reusable-modules/README.md)
7. [Development, staging, and production](13-real-world-projects/project-07-multi-environment/README.md)
8. [Jenkins and Terraform CI/CD](13-real-world-projects/project-08-jenkins-terraform-cicd/README.md)
9. [EKS infrastructure](13-real-world-projects/project-09-eks-infrastructure/README.md)
10. [Production-ready AWS infrastructure](13-real-world-projects/project-10-production-ready-aws-infrastructure/README.md)

### 14 — Interview preparation

- [Beginner questions](14-interview-preparation/beginner-questions.md)
- [Intermediate questions](14-interview-preparation/intermediate-questions.md)
- [Advanced questions](14-interview-preparation/advanced-questions.md)
- [Scenario-based questions](14-interview-preparation/scenario-based-questions.md)
- [Troubleshooting interviews](14-interview-preparation/troubleshooting-interviews.md)
- [Practical coding questions](14-interview-preparation/practical-coding-questions.md)

### 15 — Cheatsheets

- [Terraform commands](15-cheatsheets/terraform-commands.md)
- [HCL syntax](15-cheatsheets/hcl-syntax.md)
- [Functions reference](15-cheatsheets/functions-reference.md)
- [Provider reference](15-cheatsheets/providers-reference.md)
- [Best-practices checklist](15-cheatsheets/best-practices-checklist.md)

### Runnable examples

- [Basic](examples/basic/README.md) · [Intermediate](examples/intermediate/README.md) ·
  [Advanced](examples/advanced/README.md) · [AWS](examples/aws/README.md)
- [Azure](examples/azure/README.md) · [GCP](examples/gcp/README.md) ·
  [Modules](examples/modules/README.md)

## Important commands

| Command | Use |
|---|---|
| `terraform init` | Initialize a working directory, backend, providers, and modules. |
| `terraform fmt -check -recursive` | Check formatting without changing files. |
| `terraform validate` | Validate configuration syntax and internal consistency. |
| `terraform plan` | Preview proposed changes; review before applying. |
| `terraform apply` | Execute a reviewed plan after explicit approval. |
| `terraform output` | Read declared root outputs. |
| `terraform state list` | List addresses tracked in the current state. |
| `terraform show` | Inspect current state or a saved plan; treat output as sensitive. |
| `terraform destroy` | Plan and remove managed infrastructure; review carefully. |

Do not use `-auto-approve` in a learning or production workflow. Avoid
`terraform refresh` as a standalone command; use a reviewed
`terraform plan -refresh-only` and apply only when intentional. For replacements,
use `terraform plan -replace=ADDRESS` rather than deprecated `terraform taint`.
See the complete [CLI reference](04-commands-and-workflow/cli-reference.md).

## AWS setup and safety

Install the AWS CLI from the [official AWS guide](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html).
Prefer short-lived access through IAM Identity Center (`aws configure sso`),
an attached role, or OIDC federation over long-lived access keys. Verify the
active identity and region before planning:

```shell
aws sts get-caller-identity
aws configure list
```

Grant only the permissions the exercise needs. Never put AWS access keys in
Terraform variables, source files, `.tfvars`, or CI logs. Use a separate
learning account with budgets/alerts, read the plan, and destroy disposable
resources when finished. Review each project's cost notes: NAT gateways, RDS,
load balancers, EKS clusters, and running compute can incur ongoing charges.
See [credential management](09-security-and-best-practices/credential-management.md),
[IAM least privilege](09-security-and-best-practices/iam-least-privilege.md),
and [state security](05-state-management/state-security.md).

## Security and production habits

- Commit `.terraform.lock.hcl` to make provider selections reproducible; review
  lockfile changes deliberately.
- Exclude `.terraform/`, state, plans, credentials, real variable files, and
  secrets from Git. State can contain values marked sensitive.
- Use encrypted remote state with access controls and locking for collaboration.
- Pin provider/module constraints; inspect upgrades and provider changelogs.
- Use short-lived credentials and narrowly scoped execution roles.
- Run formatting, validation, tests, and policy/security checks before approval.
- Treat plan output and saved plans as sensitive artifacts; limit access and
  retention.
- Separate trusted plan/apply identities and prevent concurrent applies to one
  state.

## CI/CD overview

The recommended pipeline is **pull request → fmt/validate/tests/scans → plan →
human review → protected apply → verification**. Apply only a reviewed plan
from a trusted revision. Use OIDC or another short-lived identity mechanism,
backend locking, environment approvals, concurrency groups, protected artifacts,
and branch protections. Never expose cloud credentials to untrusted pull
requests. Read the [CI/CD guides](10-cicd-and-devops/plan-and-apply-pipeline.md).

## Completion and progress checklist

Track your own learning; checking a box means you completed and understood the
work, not merely opened the page.

- [ ] Explain the init/plan/apply workflow and how provider plugins work.
- [ ] Write typed variables, outputs, locals, conditions, and `for_each`.
- [ ] Read a plan and identify create, update, replace, and destroy actions.
- [ ] Explain why state is sensitive and configure a protected remote backend.
- [ ] Build and call a small reusable module.
- [ ] Complete projects 1–3, then at least one multi-tier or multi-environment project.
- [ ] Add a reviewed plan and protected apply stage to a CI/CD workflow.
- [ ] Run applicable validation/tests and practice state recovery safely.
- [ ] Review the security checklist and clean up disposable infrastructure.
- [ ] Complete interview and troubleshooting exercises; verify current docs.

## Troubleshooting

Start with the exact error, the working directory, Terraform/provider versions,
and whether the failure is during initialization, validation, planning, apply,
or state access. Use `terraform version`, `terraform providers`, and a fresh
`terraform validate`; do not publish debug logs or state without redacting
sensitive data. The [troubleshooting handbook](12-troubleshooting/common-errors.md)
covers provider, authentication, dependency, state, and recovery issues.

## Frequently asked questions

**Does `terraform plan` create resources?** No. It refreshes/reads remote
objects as needed and proposes actions; `apply` performs them.

**Can I commit a state file?** No. State can contain credentials and sensitive
resource attributes. Use an appropriately secured backend and backups.

**Should every environment use a workspace?** Not necessarily. Workspaces share
configuration and can be confused with security boundaries. Separate roots,
state, accounts, and permissions when isolation matters.

**Can I safely run `apply` on a pull request?** Not on untrusted code or without
review. Use a trusted workflow, reviewed plan, protected environment, and
short-lived credentials.

**Does this guide guarantee zero cloud cost?** No. Providers, regions, usage,
and cleanup status affect billing. Inspect current pricing and destroy resources
you no longer need.

## Recommended resources

- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [Terraform language documentation](https://developer.hashicorp.com/terraform/language)
- [Terraform CLI documentation](https://developer.hashicorp.com/terraform/cli)
- [Terraform Registry](https://registry.terraform.io/)
- [AWS provider documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
- [Terraform tutorials](https://developer.hashicorp.com/terraform/tutorials)

## Contributing, license, and limitations

See [CONTRIBUTING.md](CONTRIBUTING.md) for review and validation expectations.
This project is distributed under the [MIT License](LICENSE). Examples are
educational starting points, not a substitute for threat modeling, account
policy, provider documentation, cost review, or production testing. Cloud APIs
and provider schemas evolve; verify current documentation before deployment.
The scope and checks completed for this version are recorded in
[AUDIT-REPORT.md](AUDIT-REPORT.md).
