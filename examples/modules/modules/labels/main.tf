variable "name" {
  type = string
  validation {
    condition     = length(trimspace(var.name)) >= 3
    error_message = "name must contain at least three characters."
  }
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["development", "learning", "staging", "production"], var.environment)
    error_message = "environment must be development, learning, staging, or production."
  }
}

resource "terraform_data" "label" {
  input = {
    label = "${var.environment}/${var.name}"
  }
}

output "label" {
  value = terraform_data.label.output.label
}
