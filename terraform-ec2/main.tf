# Winno8 AWS Infrastructure - Root Module
# This file orchestrates all infrastructure modules

locals {
  common_tags = {
    Environment = var.environment
    Project     = "test"
    ManagedBy   = "terraform"
    Owner       = "devops-team"
    CostCenter  = "engineering"
  }

  name_prefix = "test-${var.environment}"
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Networking Module
# Creates VPC, subnets, internet gateway, and routing
module "networking" {
  source = "./modules/networking"

  vpc_cidr             = var.vpc_cidr
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, var.az_count)
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  tags = local.common_tags
}

# Security Module
# Creates security groups and NACLs
module "security" {
  source = "./modules/security"

  vpc_id                      = module.networking.vpc_id
  environment                 = var.environment
  backend_port                = var.backend_port
  allowed_backend_cidr_blocks = var.allowed_cidr_blocks
  allowed_ssh_cidr_blocks     = var.allowed_cidr_blocks
  public_subnet_cidrs         = var.public_subnet_cidrs
  private_subnet_cidrs        = var.private_subnet_cidrs
  public_subnet_ids           = module.networking.public_subnet_ids
  private_subnet_ids          = module.networking.private_subnet_ids

  tags = local.common_tags

  depends_on = [module.networking]
}

# IAM Module
# Creates IAM roles, policies, and instance profiles
module "iam" {
  source = "./modules/iam"

  environment = var.environment
  # s3_bucket_arns = [module.storage.bucket_arn]
  # secrets_arns = [
  #   module.secrets.rds_master_password_secret_arn,
  #   module.secrets.app_secrets_arn
  # ]
  enable_rds_monitoring_role = var.enable_rds_monitoring

  tags = local.common_tags
}

# Secrets Module
# Creates AWS Secrets Manager secrets for credentials
# module "secrets" {
#   source = "./modules/secrets"

#   environment          = var.environment
#   secret_name_prefix   = "winno8"
#   enable_rotation      = var.enable_secret_rotation
#   rotation_days        = var.secret_rotation_days
#   recovery_window_days = var.secret_recovery_window_days

#   tags = local.common_tags
# }

# Database Module
# Creates RDS PostgreSQL instance
module "database" {
  source      = "./modules/database"
  environment = var.environment

  instance_class              = var.db_instance_class
  allocated_storage           = var.db_allocated_storage
  database_name               = var.db_name
  master_username             = var.db_master_username
  manage_master_user_password = true
  multi_az                    = var.db_multi_az
  subnet_ids                  = module.networking.private_subnet_ids
  security_group_ids          = [module.security.database_security_group_id]

  tags = local.common_tags

  depends_on = [module.networking, module.security]
}

# Cache Module
# Creates ElastiCache Redis cluster
module "cache" {
  source      = "./modules/cache"
  environment = var.environment

  node_type          = var.redis_node_type
  num_cache_nodes    = var.redis_num_nodes
  subnet_ids         = module.networking.private_subnet_ids
  security_group_ids = [module.security.cache_security_group_id]

  tags = local.common_tags

  depends_on = [module.networking, module.security]
}

# Compute Module
# Creates EC2 instances for backend application
module "compute" {
  source      = "./modules/compute"
  environment = var.environment

  instance_type             = var.ec2_instance_type
  instance_count            = var.ec2_instance_count
  subnet_ids                = module.networking.public_subnet_ids
  security_group_ids        = [module.security.backend_security_group_id]
  key_name                  = var.ec2_key_name
  iam_instance_profile_name = module.iam.ec2_backend_instance_profile_name

  tags = local.common_tags

  depends_on = [module.networking, module.security, module.iam]
}

# Elastic IP Module
# Creates and associates Elastic IPs with backend instances
module "eip" {
  count  = var.ec2_associate_elastic_ip ? 1 : 0
  source = "./modules/eip"

  environment            = var.environment
  name_prefix            = local.name_prefix
  eip_count              = var.ec2_instance_count
  associate_to_instances = true
  instance_ids           = module.compute.instance_ids

  tags = local.common_tags

  additional_tags = {
    Purpose = "Backend Instances"
  }

  depends_on = [module.compute]
}

# ------Optional Services------

# Storage Module (Optional)
# Creates S3 buckets for object storage
# module "storage" {
#   source      = "./modules/storage"
#   environment = var.environment

#   bucket_name          = "${local.name_prefix}-assets"
#   enable_versioning    = var.s3_enable_versioning
#   enable_public_access = var.s3_enable_public_access
#   allowed_origins      = var.s3_cors_allowed_origins
#   lifecycle_rules      = var.s3_lifecycle_rules

#   tags = local.common_tags
# }

# DNS Module
# Creates Route 53 hosted zone and DNS records
# Only created when domain_name is provided
# module "dns" {
#   count       = var.domain_name != "" ? 1 : 0
#   source      = "./modules/dns"
#   environment = var.environment

#   domain_name            = var.domain_name
#   create_hosted_zone     = var.create_hosted_zone
#   backend_elastic_ips    = module.compute.elastic_ips
#   amplify_default_domain = var.amplify_enabled ? module.amplify[0].default_domain : ""
#   s3_bucket_domain       = module.storage.bucket_regional_domain_name
#   enable_health_checks   = var.enable_route53_health_checks

#   tags = local.common_tags

#   depends_on = [module.compute, module.storage]
# }

# Amplify Module
# Creates AWS Amplify app for frontend hosting
# module "amplify" {
#   count  = var.amplify_enabled ? 1 : 0
#   source = "./modules/amplify"

#   app_name       = "${local.name_prefix}-frontend"
#   repository_url = var.amplify_repository_url
#   access_token   = var.amplify_access_token
#   branch_name    = var.amplify_branch_name
#   environment_variables = merge(
#     var.amplify_environment_variables,
#     {
#       VITE_API_ENDPOINT = "https://${var.domain_name}/api"
#     }
#   )
#   custom_domain = var.amplify_custom_domain

#   tags = local.common_tags
# }
