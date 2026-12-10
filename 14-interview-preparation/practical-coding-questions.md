# Terraform Practical Coding Interview Questions

Write the answer as HCL. Adapt provider block arguments to the pinned provider version and account policy.

> Version baseline: Terraform CLI 1.17.3 checked 2026-12-10. Provider behavior and releases change; verify constraints and official documentation.

## 1. Build a variable for a non-empty service name

**Answer:** Use `variable "service_name"` with `type = string`, `description`, and validation `length(trim(var.service_name)) >= 3`. Avoid provider formatting in validation unless a provider callback is unavailable. Render `trim` and `lower` locally.

```hcl
variable "service_name" {
  type = string
  validation {
    condition     = length(trim(var.service_name)) >= 3
    error_message = "Service name must contain at least three characters."
  }
}
```

## 2. Create stable tags for each environment

**Answer:** Build a common_tags local using `merge` and environment-specific maps. Pass the map to supported provider resources, keeping required ownership tags and avoiding secret values.

```hcl
locals {
  common_tags = merge(var.base_tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}
```

## 3. Convert a list of CIDRs to a resource map

**Answer:** Use a for expression keyed by the CIDR. `toset(var.cidrs)` also works when order is irrelevant, but a keyed map makes stable addresses clearer.

```hcl
resource "aws_subnet" "example" {
  for_each   = { for cidr in var.cidrs : cidr => cidr }
  cidr_block = each.value
}
```

## 4. Write a for expression that exports enabled names

**Answer:** Filter a map of objects with `if item.enabled`, then turn matching objects into a name-keyed map. Preserve stable keys independent of list position.

```hcl
locals {
  enabled = {
    for name, item in var.services : name => item
    if item.enabled
  }
}
```

## 5. Generate three predictable names

**Answer:** Use a range with format; include a zero-padded suffix if consistent display names are needed. Do not use `count` for unrelated named objects.

```hcl
locals {
  names = [for i in range(1, 4) : format("worker-%02d", i)]
}
```

## 6. Flatten availability zones and application names

**Answer:** Use nested for expressions to produce unique composite keys and output objects. Flattener logic should be type-consistent and avoid duplicate keys.

```hcl
locals {
  placements = flatten([
    for app in var.apps : [
      for az in var.azs : { key = "${app}-${az}", app = app, az = az }
    ]
  ])
}
```

## 7. Select the first non-empty optional value

**Answer:** Use `try` only to handle absent attributes or known optional data, and provide a final literal fallback. Validate whether providers return null versus empty strings.

```hcl
locals {
  region = try(trim(var.region_override), "") != "" ? trim(var.region_override) : var.default_region
}
```

## 8. Write a safe can-based validation

**Answer:** Use `can(regex(..., var.value))` to test parsing. Avoid broad can calls that hide schema bugs; keep the error message user-actionable.

```hcl
validation {
  condition     = can(regex("^[a-z][a-z0-9-]{2,30}$", var.name))
  error_message = "Name must be lowercase, start with a letter, and contain 3â€“31 characters."
}
```

## 9. Create an S3 bucket with common safety settings

**Answer:** Declare the provider and bucket, block public ACLs/policy, and enable server-side encryption/versioning. S3 provider behavior is provider-version-specific; these resources may incur storage/request costs and vary by region.

```hcl
resource "aws_s3_bucket" "data" { bucket_prefix = "terraform-lab-" }
resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

## 10. Use a provider alias for secondary region

**Answer:** Declare an aliased provider configuration and pass it explicitly to a module/resource. Name aliases per purpose rather than provider instance number.

```hcl
provider "aws" { alias = "dr" region = "us-west-2" }
resource "aws_s3_bucket" "dr" {
  provider      = aws.dr
  bucket_prefix = "terraform-dr-"
}
```

## 11. Define an optional nested module object

**Answer:** Use `optional()` in Terraform object type constraints, with documented defaults. `optional` semantics depend on HCL/CLI support; pin a known modern version and validate defaults.

```hcl
variable "service" {
  type = object({
    name = string
    replicas = optional(number, 2)
  })
}
```

## 12. Create a moved block

**Answer:** Move a resource or module address with one-way state mapping. Test the plan before apply and do not combine moved blocks with irreversible resource changes without review.

```hcl
moved {
  from = aws_instance.legacy
  to   = aws_instance.app
}
```

## 13. Create an import block

**Answer:** Declare the desired resource and an import block using its real provider ID. Run plan to ensure configuration converges; import does not delete or rewrite provider objects.

```hcl
import {
  to = aws_s3_bucket.logs
  id = "existing-bucket-name"
}
```

## 14. Implement create_before_destroy

**Answer:** Use lifecycle only when provider resources can coexist safely. Check DNS, unique names, quotas, and destroy-before-create behavior in downstream resources.

```hcl
resource "aws_instance" "app" {
  # other arguments omitted
  lifecycle { create_before_destroy = true }
}
```

## 15. Prevent accidental destruction of a database

**Answer:** Use `prevent_destroy = true` for the managed database resource and protect state access. It may need controlled removal for retirement, but it does not protect external snapshots or backups.

```hcl
lifecycle { prevent_destroy = true }
```

## 16. Write a precondition for CIDR compatibility

**Answer:** Use a variable relationship in `precondition` and provide an actionable error. Preconditions run with graph context and may rely on known values.

```hcl
resource "aws_subnet" "main" {
  cidr_block = var.subnet_cidr
  lifecycle {
    precondition {
      condition     = can(cidrsubnet(var.subnet_cidr, 4, 0))
      error_message = "subnet_cidr must be a valid CIDR with enough address bits."
    }
  }
}
```

## 17. Write a check block for external health

**Answer:** Use `check` for advisory external assertions. Checks do not normally block apply as a hard lifecycle precondition; alert and investigate failures separately.

```hcl
check "endpoint_health" {
  data "http" "health" { url = var.health_url }
  assert {
    condition     = data.http.health.status_code == 200
    error_message = "Health endpoint did not return HTTP 200."
  }
}
```

## 18. Implement map merge with environment overrides

**Answer:** Use `merge(var.defaults, var.environment_overrides)`; later maps win. Validate keys and avoid merging secrets into logging-focused configuration.

```hcl
locals {
  effective = merge(var.default_settings, var.environment_settings)
}
```

## 19. Produce a JSON-like local value for policy

**Answer:** Use `jsonencode` to serialize a HCL value with stable keys. Provider/API parsing can still be sensitive to whitespace or schema, so use provider-native arguments when available.

```hcl
locals {
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = []
  })
}
```

## 20. Design a module interface for VPC creation

**Answer:** Expose required CIDR, optional tags and single-NAT choices, and outputs for IDs. Validate CIDRs and AZ counts, document cost implications, and keep provider configuration in the caller unless the module contract explicitly owns it.

```hcl
variable "vpc_cidr" {
  type        = string
  description = "IPv4 CIDR for the VPC"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR."
  }
}

output "vpc_id" { value = aws_vpc.main.id }
```
