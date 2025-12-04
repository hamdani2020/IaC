variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "name_prefix" {
  description = "Prefix for naming Elastic IP resources"
  type        = string
}

variable "eip_count" {
  description = "Number of Elastic IPs to create"
  type        = number
  default     = 1

  validation {
    condition     = var.eip_count > 0 && var.eip_count <= 20
    error_message = "EIP count must be between 1 and 20."
  }
}

variable "associate_to_instances" {
  description = "Whether to associate Elastic IPs to EC2 instances"
  type        = bool
  default     = false
}

variable "instance_ids" {
  description = "List of EC2 instance IDs to associate with Elastic IPs (required if associate_to_instances is true)"
  type        = list(string)
  default     = []

  validation {
    condition     = var.associate_to_instances ? length(var.instance_ids) > 0 : true
    error_message = "Instance IDs must be provided when associate_to_instances is true."
  }
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "additional_tags" {
  description = "Additional tags specific to Elastic IPs"
  type        = map(string)
  default     = {}
}
