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

