variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "project_name" {
  type    = string
  default = "eks-platform"
}
variable "kubernetes_version" {
  type    = string
  default = "1.34"
}
variable "endpoint_public_access" {
  description = "Enable the public API endpoint; restrict it with api_allowed_cidrs."
  type        = bool
  default     = false
}
variable "api_allowed_cidrs" {
  description = "Trusted IPv4 CIDRs allowed to reach the public EKS API endpoint."
  type        = list(string)
  default     = []

  validation {
    condition     = !var.endpoint_public_access || length(var.api_allowed_cidrs) > 0
    error_message = "Set api_allowed_cidrs to trusted client CIDRs when enabling the public endpoint."
  }
}
