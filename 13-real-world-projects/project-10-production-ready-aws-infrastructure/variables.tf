variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "project_name" {
  type    = string
  default = "production-platform"
}
variable "acm_certificate_arn" {
  description = "ARN of an ACM certificate in this AWS region for the ALB DNS name."
  type        = string
}
variable "db_password" {
  type      = string
  sensitive = true
  ephemeral = true
}
variable "db_password_version" {
  description = "Increment to rotate the write-only database password."
  type        = number
  default     = 1
}
variable "db_multi_az" {
  type    = bool
  default = true
}
variable "db_backup_retention_period" {
  type    = number
  default = 7
}
variable "db_deletion_protection" {
  type    = bool
  default = true
}
variable "db_final_snapshot_identifier" {
  description = "Unique identifier to use for the final RDS snapshot during teardown."
  type        = string
  default     = "production-platform-final-snapshot"
}
variable "enable_nat_gateway" {
  type    = bool
  default = true
}
