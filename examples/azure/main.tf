terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "subscription_id" {
  type        = string
  description = "Target Azure subscription ID"
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a UUID."
  }
}

variable "location" {
  type        = string
  description = "Azure region"
  default     = "East US"
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "learning" {
  name     = "rg-terraform-learning"
  location = var.location

  tags = {
    ManagedBy = "Terraform"
    Example   = "azure-basic-rg"
  }
}

output "resource_group_id" {
  value = azurerm_resource_group.learning.id
}
