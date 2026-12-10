# Module versioning

Versioned modules let consumers choose a known interface and upgrade intentionally. Publish a module with a semantic version and communicate breaking changes, provider constraints, migration steps, and supported Terraform CLI versions. A version pin is not a substitute for reviewing changes or maintaining provider locks.

## Registry source and constraint

```hcl
module "network" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "prod"
  cidr = "10.60.0.0/16"
}
```

For a registry module, `version` supports version constraints; pinning an exact release maximizes repeatability, while a tested compatible range can receive patch/minor updates on reinitialization. Choose an upgrade policy explicitly and review downloaded module changes. Local path sources do not support the module `version` argument.

For Git sources, select an immutable tag or commit reference:

```hcl
module "network" {
  source = "git::https://example.com/platform/network.git?ref=v2.3.1"
}
```

Git references are not validated using the registry `version` argument. Prefer immutable references over moving branches for reproducible deployments.

## Provider and Terraform compatibility

Modules should declare `required_version` and provider source/version constraints that match their real compatibility. Root configurations solve provider versions and commit `.terraform.lock.hcl`; module versions and provider versions are separate concerns. Update the lock file deliberately as part of a reviewed provider upgrade.

Use semantic versioning consistently: breaking input/output or resource behavior changes require a major version; compatible additions generally use minor releases. State identity follows the caller's addresses, so changing a module's resource addresses may require `moved` blocks and migration notes.

**Pitfalls:** a version constraint does not lock a registry to immutable artifacts if the release is mishandled; inspect sources and use trusted registries. Avoid broad unbounded Git branches for production. Do not assume upgrading a module is state-neutral.

**References:** [Module sources](https://developer.hashicorp.com/terraform/language/modules/sources), [Registry module requirements](https://developer.hashicorp.com/terraform/registry/modules/publish), [Version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints), [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).
