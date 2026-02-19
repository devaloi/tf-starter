variable "role_name" {
  description = "IAM role name"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{1,64}$", var.role_name))
    error_message = "Role name must be alphanumeric with hyphens, max 64 characters."
  }
}

variable "trusted_services" {
  description = "AWS services that can assume this role"
  type        = list(string)
}

variable "policy_arns" {
  description = "Managed policy ARNs to attach to the role"
  type        = list(string)
  default     = []
}

variable "inline_policy" {
  description = "Inline policy JSON document (optional)"
  type        = string
  default     = ""
}

variable "create_instance_profile" {
  description = "Create an instance profile for the role"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}
