# Cross-account deployment

Cross-account infrastructure should use an explicitly configured provider identity per account, least-privilege role assumption, and clear state ownership. Keep credentials outside configuration and validate the effective account before planning or applying.

## AWS provider alias

```hcl
provider "aws" {
  region = var.primary_region
}

provider "aws" {
  alias  = "shared_services"
  region = var.primary_region

  assume_role {
    role_arn    = var.shared_services_role_arn
    session_name = "terraform-shared-services"
  }
}

resource "aws_kms_key" "shared" {
  provider                = aws.shared_services
  description             = "Key for shared service data"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}
```

The execution identity needs permission to assume the target role, and the target role trust policy must authorize the intended principal with appropriate conditions. The role's permissions should be limited to required resources/actions. Use external IDs or other confused-deputy protections where the trust relationship requires them. Do not place static access keys in provider blocks.

For a child module, pass an alias explicitly:

```hcl
module "shared" {
  source = "./modules/shared"
  providers = {
    aws = aws.shared_services
  }
}
```

Check account identity through a provider data source or a CI guard before applying. Keep states separated when accounts have different owners, permissions, or lifecycle. A state reader may learn sensitive details about every resource in that state.

**Pitfalls:** aliases silently omitted from a module mapping can deploy into the default account. Role trust and permissions are separate policies. Provider credentials and backend credentials are also separate concerns; an AWS provider assume-role configuration does not automatically configure the S3 backend identity.

**References:** [AWS provider configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs), [Provider aliases](https://developer.hashicorp.com/terraform/language/providers/configuration#alias-multiple-provider-configurations), [Providers in modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers), [AWS IAM role assumption](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use.html).
