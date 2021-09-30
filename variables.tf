variable "project_name" {
  description = "Lowercase project prefix used in resource names."
  type        = string
  default     = "thanu-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}$", var.project_name)) && !can(regex("--|-$", var.project_name))
    error_message = "Use 1-21 lowercase letters, digits or single hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Environment name used for tagging."
  type        = string
  default     = "demo"
}

variable "primary_region" {
  description = "Region where the application infrastructure runs."
  type        = string
  default     = "ap-south-1"
}

variable "recovery_region" {
  description = "Region receiving cross-region database backup copies."
  type        = string
  default     = "ap-southeast-1"
}

variable "deployment_mode" {
  description = "Use recovery to build the application infrastructure without creating a database or backup plan."
  type        = string
  default     = "primary"

  validation {
    condition     = contains(["primary", "recovery"], var.deployment_mode)
    error_message = "Deployment mode must be primary or recovery."
  }
}

variable "vpc_cidr" {
  description = "A /16 CIDR block for the VPC."
  type        = string
  default     = "10.40.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && try(cidrnetmask(var.vpc_cidr) == "255.255.0.0", false)
    error_message = "VPC CIDR must be a valid IPv4 /16 network."
  }
}

