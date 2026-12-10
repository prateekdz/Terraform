output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.custom_vpc.vpc_id
}

output "subnet_id" {
  description = "The ID of the Subnet"
  value       = module.custom_vpc.subnet_id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.custom_vpc.vpc_cidr_block
}

output "project_name" {
  description = "The name of the project"
  value       = var.project_name
}