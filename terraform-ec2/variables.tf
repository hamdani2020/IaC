# General Variables
variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "az_count" {
  description = "Number of availability zones to use"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "AZ count must be between 2 and 3."
  }
}

# Networking Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

# Security Variables
variable "backend_port" {
  description = "Backend application port"
  type        = number
  default     = 3000

  validation {
    condition     = var.backend_port >= 1024 && var.backend_port <= 65535
    error_message = "Backend port must be between 1024 and 65535."
  }
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access backend (use specific IPs in production)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# EC2 Variables
variable "ec2_instance_type" {
  description = "EC2 instance type for backend servers"
  type        = string
  default     = "t3.micro"
}

variable "ec2_instance_count" {
  description = "Number of backend EC2 instances"
  type        = number
  default     = 1

  validation {
    condition     = var.ec2_instance_count >= 1 && var.ec2_instance_count <= 10
    error_message = "Instance count must be between 1 and 10."
  }
}

variable "ec2_key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = ""
}

variable "ec2_associate_elastic_ip" {
  description = "Associate Elastic IP with EC2 instances"
  type        = bool
  default     = true
}

# Database Variables
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
  default     = 20

  validation {
    condition     = var.db_allocated_storage >= 20 && var.db_allocated_storage <= 1000
    error_message = "Allocated storage must be between 20 and 1000 GB."
  }
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "winno8"
}

variable "db_master_username" {
  description = "Master username for RDS"
  type        = string
  default     = "postgres"
}

variable "db_multi_az" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
  default     = false
}

variable "enable_rds_monitoring" {
  description = "Enable RDS enhanced monitoring"
  type        = bool
  default     = false
}

# Redis Variables
variable "redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_num_nodes" {
  description = "Number of Redis cache nodes (replicas + 1)"
  type        = number
  default     = 1

  validation {
    condition     = var.redis_num_nodes >= 1 && var.redis_num_nodes <= 6
    error_message = "Redis node count must be between 1 and 6."
  }
}

# S3 Variables
# variable "s3_enable_versioning" {
#   description = "Enable S3 bucket versioning"
#   type        = bool
#   default     = true
# }

# variable "s3_enable_public_access" {
#   description = "Enable public read access to S3 bucket objects"
#   type        = bool
#   default     = false
# }

# variable "s3_cors_allowed_origins" {
#   description = "CORS allowed origins for S3 bucket"
#   type        = list(string)
#   default     = []
# }

# variable "s3_lifecycle_rules" {
#   description = "S3 lifecycle rules for cost optimization"
#   type = list(object({
#     id                       = string
#     enabled                  = bool
#     transition_days          = number
#     transition_storage_class = string
#   }))
#   default = [
#     {
#       id                       = "intelligent-tiering"
#       enabled                  = true
#       transition_days          = 30
#       transition_storage_class = "INTELLIGENT_TIERING"
#     }
#   ]
# }

# Secrets Manager Variables 
# variable "enable_secret_rotation" {
#   description = "Enable automatic secret rotation"
#   type        = bool
#   default     = false
# }

# variable "secret_rotation_days" {
#   description = "Number of days between secret rotations"
#   type        = number
#   default     = 30
# }

# variable "secret_recovery_window_days" {
#   description = "Recovery window in days before permanent secret deletion"
#   type        = number
#   default     = 7

#   validation {
#     condition     = var.secret_recovery_window_days >= 7 && var.secret_recovery_window_days <= 30
#     error_message = "Recovery window must be between 7 and 30 days."
#   }
# }

# DNS Variables (Optional)
# variable "domain_name" {
#   description = "Primary domain name for the application"
#   type        = string
#   default     = ""
# }

# variable "create_hosted_zone" {
#   description = "Create new Route 53 hosted zone (false if importing existing)"
#   type        = bool
#   default     = true
# }

# variable "enable_route53_health_checks" {
#   description = "Enable Route 53 health checks for backend"
#   type        = bool
#   default     = false
# }

# Amplify Variables (Optional)
# variable "amplify_enabled" {
#   description = "Enable AWS Amplify for frontend hosting"
#   type        = bool
#   default     = false
# }

# variable "amplify_repository_url" {
#   description = "Git repository URL for Amplify app"
#   type        = string
#   default     = ""
# }

# variable "amplify_access_token" {
#   description = "Git access token for Amplify repository connection"
#   type        = string
#   default     = ""
#   sensitive   = true
# }

# variable "amplify_branch_name" {
#   description = "Git branch to deploy with Amplify"
#   type        = string
#   default     = "main"
# }

# variable "amplify_environment_variables" {
#   description = "Environment variables for Amplify build"
#   type        = map(string)
#   default     = {}
# }

# variable "amplify_custom_domain" {
#   description = "Custom domain for Amplify app (optional)"
#   type        = string
#   default     = ""
# }


# Customer Assume Role
variable "customer_account_id" {
  description = "The AWS Account of the customer where resources will be provisioned"
  type        = string
  default     = ""
}

variable "customer_role_name" {
  description = "The name of the IAM role in the customer's account to assume"
  type        = string
  default     = ""
}
