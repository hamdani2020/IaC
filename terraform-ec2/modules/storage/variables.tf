variable "bucket_name" {
  description = "S3 bucket name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    error_message = "Bucket name must be DNS-compliant: lowercase letters, numbers, and hyphens only."
  }
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "enable_versioning" {
  description = "Enable S3 versioning"
  type        = bool
  default     = true
}

variable "enable_public_access" {
  description = "Enable public read access to bucket objects"
  type        = bool
  default     = false
}

variable "allowed_origins" {
  description = "CORS allowed origins for web application access"
  type        = list(string)
  default     = []
}

variable "lifecycle_rules" {
  description = "S3 lifecycle rules for cost optimization"
  type = list(object({
    id                       = string
    enabled                  = bool
    transition_days          = number
    transition_storage_class = string
  }))
  default = [
    {
      id                       = "intelligent-tiering"
      enabled                  = true
      transition_days          = 30
      transition_storage_class = "INTELLIGENT_TIERING"
    }
  ]
}

variable "glacier_transition_days" {
  description = "Number of days before transitioning to Glacier"
  type        = number
  default     = 90
}

variable "old_version_expiration_days" {
  description = "Number of days before deleting old versions"
  type        = number
  default     = 180
}

variable "iam_role_arns" {
  description = "List of IAM role ARNs that should have access to the bucket"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
