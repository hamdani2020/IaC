variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "backend_port" {
  description = "Backend application port"
  type        = number
  default     = 3000

  validation {
    condition     = var.backend_port >= 3000 && var.backend_port <= 8080
    error_message = "Backend port must be between 3000 and 8080."
  }
}

variable "allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to SSH into backend instances"
  type        = list(string)
  default     = []
}

variable "allowed_backend_cidr_blocks" {
  description = "CIDR blocks allowed to access backend application"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks of public subnets for NACL rules"
  type        = list(string)
  default     = []
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks of private subnets for NACL rules"
  type        = list(string)
  default     = []
}

variable "public_subnet_ids" {
  description = "IDs of public subnets for NACL association"
  type        = list(string)
  default     = []
}

variable "private_subnet_ids" {
  description = "IDs of private subnets for NACL association"
  type        = list(string)
  default     = []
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
