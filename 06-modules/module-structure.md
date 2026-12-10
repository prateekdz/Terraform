# Module structure

Terraform loads all `.tf` and `.tf.json` files in a directory as one module. Splitting declarations across files is for human organization only; filenames do not create scope or execution order.

## A practical layout

```text
modules/
  secure_bucket/
    versions.tf       # required Terraform and provider versions
    main.tf           # resources and data sources
    variables.tf      # public inputs
    outputs.tf        # public outputs
    README.md         # usage contract
    examples/
      basic/
        main.tf
    tests/
      bucket.tftest.hcl
```

For small modules, fewer files may be clearer. Split by capability or domain when the module grows; do not make a separate file for every resource just to imply ordering. Terraform derives dependencies from references, not lexical order.

Declare dependency requirements in `versions.tf`:

```hcl
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}
```

Choose ranges that reflect tested compatibility and let root configurations maintain the provider lock file. A reusable child module should normally declare provider source/version requirements, not credentials or a fixed provider configuration.

## Keep interfaces intentional

Treat variables and outputs as the module's public API. Give each a description, explicit type, and validations where useful. Keep internal values local. README usage should state required provider setup, permissions, assumptions, resource ownership, examples, and upgrade-impacting changes. Put complete runnable examples in subdirectories that are not automatically loaded as part of the module.

**Pitfalls:** a `main.tf` name is a convention, not a requirement. Nested modules are not automatically loaded; they must be called. Large inline examples placed in the module root become active configuration. Avoid checking credentials, state, plans, or generated `.terraform` content into examples.

**References:** [Module structure](https://developer.hashicorp.com/terraform/language/modules/develop/structure), [Module development](https://developer.hashicorp.com/terraform/language/modules/develop), [Terraform configuration files](https://developer.hashicorp.com/terraform/language/files).
