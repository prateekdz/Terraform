# Private modules

Private modules share reusable infrastructure patterns inside an organization without making their source public. Hosting choices include a private registry (such as HCP Terraform/Enterprise) or a private version-control repository. Access, authentication, versioning, and execution environment must all be planned.

## Private registry source

```hcl
module "baseline" {
  source  = "app.terraform.io/acme/network/aws"
  version = "~> 2.4"

  environment = "production"
  cidr_block  = "10.80.0.0/16"
}
```

Configure CLI credentials using the supported login/credentials workflow or the automation platform's secure credential mechanism. Never commit tokens in module source, `.terraformrc`, backend configuration, shell history, or CI logs. Grant consumers access only to the modules they need and rotate/revoke credentials according to organizational policy.

## Private VCS source

```hcl
module "baseline" {
  source = "git::ssh://git@example.com/platform/tf-network.git?ref=v2.4.0"
}
```

Pin a tag or commit for repeatable builds; a branch can move between initializations. Ensure CI can access the repository using a narrowly scoped deploy key or workload identity. Do not embed credentials in the URL.

Private modules should have an owner, supported CLI/provider versions, changelog, semantic releases, examples, test coverage, and a deprecation policy. Avoid passing secrets as module inputs unless the provider requires them; inputs can persist in state.

**Pitfalls:** being private does not eliminate the need to review dependencies or secure module registry credentials. Terraform CLI private VCS/registry downloads differ from HCP Terraform workspace/run integration; ensure the runner is authorized for both source retrieval and infrastructure operations.

**References:** [Module sources](https://developer.hashicorp.com/terraform/language/modules/sources), [Private registry](https://developer.hashicorp.com/terraform/cloud-docs/registry), [CLI credentials](https://developer.hashicorp.com/terraform/cli/config/config-file#credentials), [Git source references](https://developer.hashicorp.com/terraform/language/modules/sources#selecting-a-revision).
