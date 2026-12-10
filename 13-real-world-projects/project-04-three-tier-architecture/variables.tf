variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "project_name" {
  type    = string
  default = "three-tier"
}
variable "db_username" {
  type      = string
  sensitive = true
  default   = "appadmin"
}
variable "db_password" {
  type      = string
  sensitive = true
  ephemeral = true
}
variable "db_password_version" {
  type    = number
  default = 1
}
variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}
