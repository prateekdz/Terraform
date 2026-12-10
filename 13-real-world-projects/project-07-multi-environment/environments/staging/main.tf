terraform {
  required_version = ">= 1.10.0, < 2.0.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Environment = "staging"
      ManagedBy   = "Terraform"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_suffix" {
  description = "Unique suffix to keep bucket names distinct across accounts/organizations."
  type        = string
  default     = "learning"
}

module "bucket" {
  source      = "../../modules/encrypted_bucket"
  name_prefix = "multi-env-staging-${var.project_suffix}"
}

output "bucket_name" {
  value = module.bucket.bucket_name
}
