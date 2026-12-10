terraform {
  required_version = ">= 1.17.3, < 2.0.0"
}

variable "services" {
  description = "Services keyed by a stable name"
  type = map(object({
    port    = number
    enabled = bool
  }))
  default = {
    api = { port = 8080, enabled = true }
    web = { port = 443, enabled = true }
  }

  validation {
    condition     = alltrue([for service in var.services : service.port > 0 && service.port <= 65535])
    error_message = "Every port must be between 1 and 65535."
  }
}

locals {
  enabled_services = {
    for name, service in var.services : name => service
    if service.enabled
  }
}

resource "terraform_data" "service" {
  for_each = local.enabled_services

  input = {
    name = each.key
    port = each.value.port
  }
}

output "service_names" {
  value = sort(keys(terraform_data.service))
}
