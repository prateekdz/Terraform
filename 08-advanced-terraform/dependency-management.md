# Dependency management

Terraform manages two related dependency layers: provider and module packages, and the dependency graph between managed objects. Pin and review package upgrades; express infrastructure dependencies through references wherever possible.

## Provider requirements and lock file

```hcl
terraform {
  required_version = ">= 1.17.3"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

The root configuration's `.terraform.lock.hcl` records selected provider versions and checksums; commit it to version control and update it deliberately with `terraform init -upgrade` after reviewing release notes. The lock file does not lock arbitrary module source revisions. Pin registry module versions or immutable Git refs separately.

Terraform infers edges from references such as `subnet_id = aws_subnet.app.id`. Use `depends_on` only for a genuine hidden dependency that cannot be represented through an argument reference. A broad dependency can delay planning and create unnecessary replacements. Understand that data sources can be deferred until apply if their arguments depend on changing resources.

For CI, install providers from trusted registries/mirrors and keep credentials scoped. Validate dependency changes with `terraform init`, `terraform validate`, and a reviewed plan. Do not copy `.terraform` as a dependency lock or commit downloaded provider binaries.

**Pitfalls:** overly broad constraints permit unexpected upgrades; overly narrow constraints can block compatible modules. A provider constraint is not the selected version—that is recorded in the lock file. `depends_on` cannot fix a missing data flow or guarantee behavior external to Terraform.

**References:** [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock), [Provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements), [Dependency graph](https://developer.hashicorp.com/terraform/internals/graph), [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).
