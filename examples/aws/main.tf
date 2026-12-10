terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix for a globally unique S3 bucket name"
  default     = "terraform-learning"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{2,20}$", var.name_prefix))
    error_message = "name_prefix must use lowercase letters, digits, or hyphens."
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Example   = "aws-basic-bucket"
    }
  }
}

resource "aws_s3_bucket" "learning" {
  bucket_prefix = "${var.name_prefix}-"
}

resource "aws_s3_bucket_public_access_block" "learning" {
  bucket                  = aws_s3_bucket.learning.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "learning" {
  bucket = aws_s3_bucket.learning.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "bucket_name" {
  value = aws_s3_bucket.learning.id
}
