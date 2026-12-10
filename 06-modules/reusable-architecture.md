# Reusable Terraform architecture

Reusable Terraform architecture separates stable capabilities from environment-specific orchestration. A practical design often has reusable child modules for coherent components and a thin root module per environment that composes them, chooses providers, and supplies account/region-specific inputs.

## Example root composition

```hcl
module "network" {
  source = "git::ssh://git@example.com/platform/network.git?ref=v3.1.0"

  name       = var.environment
  cidr_block = var.network_cidr
  tags       = local.common_tags
}

module "application" {
  source = "git::ssh://git@example.com/platform/app-service.git?ref=v2.2.0"

  subnet_ids = module.network.private_subnet_ids
  tags       = local.common_tags
}
```

The root is the integration layer: it owns provider configuration, environment variables, module versions, and connectivity among outputs. Each child module should own a bounded set of resources and expose a stable API. Avoid duplicating provider credentials or account IDs in module code.

## Boundaries and contracts

Choose module and state boundaries based on ownership, deployment cadence, failure impact, and authorization needs. Modules within one root share a state and apply lifecycle; separate states provide independent lifecycle but need an explicit data interface. Do not use `terraform_remote_state` when consumers should not receive broad read access to state—publish a narrow contract through an approved parameter or service-discovery store.

Use compatible version constraints, semantic releases, tests, and `moved` blocks for address refactors. Provider aliases support cross-region/account composition, but role assumptions and permissions should be configured centrally and verified. Keep environment differences in typed variables, not copy-pasted forks.

**Pitfalls:** over-generalized modules accumulate conditionals and obscure behavior. Overly granular modules create difficult interfaces and coupling. Treating a module boundary as an isolation boundary is a security mistake; IAM and state access are controlled elsewhere.

**References:** [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition), [Module design](https://developer.hashicorp.com/terraform/language/modules/develop), [State boundaries](https://developer.hashicorp.com/terraform/language/state), [Provider aliases](https://developer.hashicorp.com/terraform/language/providers/configuration#alias-multiple-provider-configurations).
