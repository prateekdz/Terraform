terraform {
  required_version = ">= 1.17.3, < 2.0.0"
}

module "labels" {
  source = "./modules/labels"

  name        = "checkout-api"
  environment = "learning"
}

output "label" {
  value = module.labels.label
}
