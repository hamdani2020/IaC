# Networking Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.networking.private_subnet_ids
}

# Security Outputs
output "backend_security_group_id" {
  description = "ID of the backend security group"
  value       = module.security.backend_security_group_id
}

output "database_security_group_id" {
  description = "ID of the database security group"
  value       = module.security.database_security_group_id
}

output "cache_security_group_id" {
  description = "ID of the cache security group"
  value       = module.security.cache_security_group_id
}

# Compute Outputs
output "backend_instance_ids" {
  description = "IDs of backend EC2 instances"
  value       = module.compute.instance_ids
}

output "backend_private_ips" {
  description = "Private IP addresses of backend instances"
  value       = module.compute.instance_private_ips
}

output "backend_elastic_ips" {
  description = "Elastic IP addresses of backend instances"
  value       = var.ec2_associate_elastic_ip ? module.eip[0].eip_public_ips : []
}

output "backend_elastic_ip_allocation_ids" {
  description = "Elastic IP allocation IDs for backend instances"
  value       = var.ec2_associate_elastic_ip ? module.eip[0].eip_ids : []
}

# Database Outputs
output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = module.database.endpoint
}

output "rds_database_name" {
  description = "RDS database name"
  value       = module.database.database_name
}

output "rds_port" {
  description = "RDS database port"
  value       = module.database.port
}

# Cache Outputs
output "redis_endpoint" {
  description = "Redis primary endpoint"
  value       = module.cache.redis_endpoint
}

output "redis_port" {
  description = "Redis port"
  value       = module.cache.redis_port
}

# Storage Outputs
# output "s3_bucket_id" {
#   description = "S3 bucket ID"
#   value       = module.storage.bucket_id
# }

# output "s3_bucket_arn" {
#   description = "S3 bucket ARN"
#   value       = module.storage.bucket_arn
# }

# output "s3_bucket_domain_name" {
#   description = "S3 bucket domain name"
#   value       = module.storage.bucket_domain_name
# }

# DNS Outputs
# output "route53_zone_id" {
#   description = "Route 53 hosted zone ID"
#   value       = var.domain_name != "" ? module.dns[0].zone_id : null
# }

# output "route53_name_servers" {
#   description = "Route 53 name servers for domain delegation"
#   value       = var.domain_name != "" ? module.dns[0].name_servers : []
# }

# IAM Outputs
output "ec2_backend_role_arn" {
  description = "ARN of EC2 backend IAM role"
  value       = module.iam.ec2_backend_role_arn
}

output "ec2_backend_instance_profile_name" {
  description = "Name of EC2 backend instance profile"
  value       = module.iam.ec2_backend_instance_profile_name
}

# # Secrets Outputs
# output "rds_master_password_secret_arn" {
#   description = "ARN of RDS master password secret"
#   value       = module.secrets.rds_master_password_secret_arn
#   sensitive   = true
# }

# output "app_secrets_arn" {
#   description = "ARN of application secrets"
#   value       = module.secrets.app_secrets_arn
#   sensitive   = true
# }

# Amplify Outputs
# output "amplify_app_id" {
#   description = "Amplify app ID"
#   value       = var.amplify_enabled ? module.amplify[0].app_id : null
# }

# output "amplify_default_domain" {
#   description = "Amplify default domain"
#   value       = var.amplify_enabled ? module.amplify[0].default_domain : null
# }

# output "amplify_app_url" {
#   description = "Amplify application URL"
#   value       = var.amplify_enabled ? module.amplify[0].app_url : null
# }

output "assume-role-arn" {
  description = "The ARN of the IAM Role in the Customer Account that Terraform is configure to assume"
  value       = "arn:aws:iam::${var.customer_account_id}:role/${var.customer_role_name}"
}

# Summary Output
output "deployment_summary" {
  description = "Summary of deployed infrastructure"
  value = {
    environment    = var.environment
    region         = var.aws_region
    vpc_id         = module.networking.vpc_id
    backend_ips    = var.ec2_associate_elastic_ip ? module.eip[0].eip_public_ips : module.compute.instance_public_ips
    rds_endpoint   = module.database.endpoint
    redis_endpoint = module.cache.redis_endpoint
    # s3_bucket      = module.storage.bucket_id
    # route53_zone   = var.domain_name != "" ? module.dns[0].zone_id : "Not configured"
    # amplify_url    = var.amplify_enabled ? module.amplify[0].app_url : "Not enabled"
  }
}
