terraform {
  required_version = ">= 1.17.3, < 2.0.0"
}

variable "name" {
  description = "Name used for the local example"
  type        = string
  default     = "terraform-basic"

  validation {
    condition     = length(trimspace(var.name)) >= 3
    error_message = "name must contain at least three characters."
  }
}

locals {
  normalized_name = lower(trimspace(var.name))
}

resource "terraform_data" "example" {
  input = {
    name  = local.normalized_name
    index = 1
  }
}

output "example_value" {
  description = "A value produced from local HCL data"
  value       = terraform_data.example.output
}
