# Module composition

Composition connects focused modules through inputs and outputs in a root module. The root owns environment-specific choices and supplies providers; child modules implement reusable capabilities. Use references between module outputs and inputs so Terraform can construct the dependency graph.

## Wire a service to a network

```hcl
module "network" {
  source = "./modules/network"

  name       = var.environment
  cidr_block = var.network_cidr
}

module "service" {
  source = "./modules/service"

  name       = var.environment
  subnet_ids = module.network.private_subnet_ids
  vpc_id     = module.network.vpc_id
}
```

The direct output references create implicit ordering where needed. Avoid `depends_on` unless a dependency is real but cannot be expressed as a data reference; broad module-level dependencies can make plans opaque.

## Provider aliases

The root can pass aliased providers explicitly to a child:

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "secondary"
  region = "us-west-2"
}

module "replica" {
  source = "./modules/replica"

  providers = {
    aws = aws.secondary
  }
}
```

The child declares the provider requirement and, when it directly uses a named alias, declares it under `configuration_aliases`. Provider configurations and credentials belong to the caller. Verify account and region identity for every alias, especially cross-account calls.

Composition can become confusing when a child creates its own nested modules or abstracts away too much. Keep data flow visible and outputs minimal but sufficient. Separate state boundaries are operational boundaries, not ordinary module nesting.

**Pitfalls:** provider aliases must be mapped deliberately; otherwise child resources may use the default account/region. Module dependencies do not isolate permissions or state. Avoid hidden provider configurations in child modules, which can constrain `count`/`for_each` use and reuse.

**References:** [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition), [Providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers), [Provider configuration](https://developer.hashicorp.com/terraform/language/providers/configuration).
