variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "s3_bucket_arns" {
  description = "List of S3 bucket ARNs for access"
  type        = list(string)
  default     = []
}

variable "secrets_arns" {
  description = "List of Secrets Manager ARNs for access"
  type        = list(string)
  default     = []
}

variable "enable_rds_monitoring_role" {
  description = "Create RDS enhanced monitoring role"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
