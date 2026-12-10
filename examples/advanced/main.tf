terraform {
  required_version = ">= 1.17.3, < 2.0.0"
}

variable "revision" {
  description = "A non-secret revision marker"
  type        = string
  default     = "1"

  validation {
    condition     = can(regex("^[0-9]+$", var.revision))
    error_message = "revision must contain only digits."
  }
}

resource "terraform_data" "base" {
  input = { revision = var.revision }

  lifecycle {
    precondition {
      condition     = can(regex("^[0-9]+$", var.revision))
      error_message = "revision must be numeric."
    }
  }
}

resource "terraform_data" "derived" {
  input = {
    revision = terraform_data.base.output.revision
  }

  lifecycle {
    replace_triggered_by = [terraform_data.base]
  }
}

output "revision" {
  value = terraform_data.derived.output.revision
}
