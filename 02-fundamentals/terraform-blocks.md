# Terraform Configuration Blocks

Terraform configuration is organized into blocks. A block has a type, optional labels, and a body of arguments or nested blocks. The required blocks depend on the configuration and providers in use.

## Important block types

- `terraform`: CLI constraints, required providers, and backend/cloud configuration.
- `provider`: configures a provider instance.
- `resource`: declares an object Terraform manages.
- `data`: reads information managed elsewhere.
- `variable`: declares module inputs.
- `output`: exposes module results.
- `locals`: names derived expressions.
- `module`: calls a child module.

```hcl
terraform {
  required_version = ">= 1.17.0, < 2.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "region" {
  type        = string
  description = "Provider region"
}

provider "aws" {
  region = var.region
}
```

This excerpt declares version requirements and configuration, not credentials. Provider arguments and resource schemas vary by provider and version.

## Files and modules

Terraform loads all `.tf` and `.tf.json` files in the current module directory together; filenames do not define evaluation order. A directory is a module boundary. Nested directories are not automatically loaded as part of the root module—call them with a `module` block.

Use descriptive filenames to organize concerns, but avoid duplicating a block across files. The formatter and validator operate on the module configuration as a whole.

## Style and errors

Arguments use `name = expression`; nested blocks use braces and may repeat if the schema allows them. Quote strings, use commas only where the expression grammar requires them (for example, objects and function calls), and run `terraform fmt`.

Common mistakes include putting files in a child folder without declaring a module, configuring a provider not declared in `required_providers`, and confusing a resource argument with a Terraform meta-argument. See [HCL syntax](../03-terraform-language/hcl-syntax.md) and [configuration language reference](https://developer.hashicorp.com/terraform/language).
