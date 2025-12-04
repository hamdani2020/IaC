variable "domain_name" {
  description = "Primary domain name for Route 53 hosted zone"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]\\.[a-z]{2,}$", var.domain_name))
    error_message = "Domain name must be a valid DNS domain."
  }
}

variable "create_hosted_zone" {
  description = "Create new hosted zone (false if importing existing)"
  type        = bool
  default     = true
}

variable "backend_elastic_ips" {
  description = "List of backend Elastic IPs for A records"
  type        = list(string)
  default     = []
}

variable "amplify_default_domain" {
  description = "Amplify default domain for CNAME record"
  type        = string
  default     = ""
}

variable "s3_bucket_domain" {
  description = "S3 bucket domain for assets CNAME"
  type        = string
  default     = ""
}

variable "enable_health_checks" {
  description = "Enable Route 53 health checks for backend API"
  type        = bool
  default     = false
}

variable "health_check_path" {
  description = "Path for health check endpoint"
  type        = string
  default     = "/health"
}

variable "health_check_port" {
  description = "Port for health check"
  type        = number
  default     = 3000
}

variable "api_subdomain" {
  description = "Subdomain for backend API (e.g., 'api' for api.example.com)"
  type        = string
  default     = "api"
}

variable "assets_subdomain" {
  description = "Subdomain for S3 assets (e.g., 'assets' for assets.example.com)"
  type        = string
  default     = "assets"
}

variable "frontend_subdomain" {
  description = "Subdomain for frontend (empty for root domain, 'www' for www.example.com)"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
