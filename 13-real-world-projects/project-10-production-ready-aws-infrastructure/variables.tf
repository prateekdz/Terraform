variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "project_name" {
  type    = string
  default = "production-platform"
}
variable "db_password" {
  type      = string
  sensitive = true
  ephemeral = true
}
variable "enable_nat_gateway" {
  type    = bool
  default = true
}
