# Repository Audit Report

**Audit date:** 2026-12-10

**Terraform CLI baseline:** 1.17.3

**AWS provider baseline:** 6.75.0 (`~> 6.0`)
**Scope:** Repository content and local Terraform configuration validation.

## Files and coverage

- Created the topic-wise documentation folders `01-introduction` through
  `12-troubleshooting`, covering Terraform concepts/HCL/CLI, state, modules,
  AWS, advanced workflows, security, CI/CD, multi-cloud, and recovery.
- Created ten project directories under `13-real-world-projects`, with
  Terraform source, inputs, outputs, example variables where applicable, and
  project-specific instructions.
- Added six interview guides with the requested question counts: 50 beginner,
  50 intermediate, 50 advanced, 30 scenario-based, 20 troubleshooting, and 20
  practical coding questions.
- Added five cheatsheets and runnable examples for basic, intermediate,
  advanced, AWS, Azure, GCP, and local modules.
- Added root landing page, `CONTRIBUTING.md`, MIT `LICENSE`, `.gitignore`, and
  the root AWS provider dependency lock file.
- Repository at audit time contains 154 Markdown files, 71 Terraform files,
  and 10 project directories. No empty Markdown files were found.

## Validation performed

- Ran `terraform fmt -recursive` over the repository; formatting completed.
- Ran `terraform fmt -check -recursive` for the root configuration and VPC
  module; passed.
- Ran `terraform init` and `terraform validate` for the root module and each
  standalone AWS project root/environment (including EKS), plus AWS, Azure,
  GCP, basic, intermediate, advanced, and module example roots.
- Verified the root AWS provider lock entry resolves to 6.75.0 and the lock
  file remains trackable by Git.
- Verified `.terraform/`, state, plans, and real `.tfvars` paths are ignored.
- Checked the requested interview item counts and the project directory count.
- Checked Markdown code-fence balance and relative links; the final run is
  recorded below after the report was added.
- No `terraform plan`, `terraform apply`, or cloud deployment was performed.
  No cloud resources were created.

## Issues found and fixed

- Added the missing landing-page navigation and professional contribution,
  license, and ignore files.
- Updated the root AWS provider constraint from v5 to `~> 6.0` and generated a
  root lock file for AWS provider v6.75.0.
- Added local sample HTML and Terraform object uploads for the private
  CloudFront/S3 site project.
- Separated the three-tier example's app and database subnets; added NAT egress
  for app instances and isolated route tables for database subnets.
- Added ephemeral/write-only database password usage to applicable AWS
  projects and improved RDS backup/deletion controls in the production-inspired
  example.
- Added staging as a separate environment root and clarified environment
  commands/state boundaries.
- Restricted public EKS API access by default and added CIDR validation for
  enabling it.
- Corrected a duplicate module variable declaration and an S3 versioning block
  accidentally nested inside a different resource.
- Corrected the HCL `trim` calls to `trimspace` after validation found missing
  required function arguments.
- Clarified native S3 lockfile use and the deprecated DynamoDB-lock migration.
- Tightened the GitHub Actions example so cloud-authenticated plan/apply jobs
  run only from trusted main-branch code, with environment approval and
  workflow concurrency controls.

## Remaining limitations

- Cloud examples were validated statically only. They were not planned,
  applied, integration-tested, or checked against live account quotas,
  credentials, policy, regional availability, and pricing.
- Mermaid diagrams were reviewed as source but not rendered by a Mermaid
  renderer.
- Third-party GitHub Actions in the documentation use readable version tags
  rather than immutable SHAs in the example; organizations should pin reviewed
  SHAs according to their supply-chain policy.
- Project 10 is intentionally described as production-inspired, not
  production-ready. It requires a pre-existing ACM certificate and still needs
  workload-specific security, resilience, observability, compliance, DNS, and
  operational review.
- Some provider installation tests used a local filesystem mirror after direct
  provider downloads timed out. The root lock file is the canonical checked-in
  lock; independently initialized example roots should generate and commit
  their own platform-appropriate lock files when adopted.
