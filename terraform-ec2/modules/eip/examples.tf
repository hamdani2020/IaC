# Example 1: Standalone Elastic IPs (for NAT Gateway, Load Balancers, etc.)
# module "nat_eip" {
#   source = "./modules/eip"
#
#   environment  = "prod"
#   name_prefix  = "myapp-prod-nat"
#   eip_count    = 2
#
#   tags = {
#     Project   = "MyApp"
#     ManagedBy = "terraform"
#   }
#
#   additional_tags = {
#     Purpose = "NAT Gateway"
#   }
# }

# Example 2: Elastic IPs with EC2 Instance Association
# module "backend_eip" {
#   source = "./modules/eip"
#
#   environment             = "prod"
#   name_prefix             = "myapp-prod-backend"
#   eip_count               = 3
#   associate_to_instances  = true
#   instance_ids            = module.compute.instance_ids
#
#   tags = {
#     Project   = "MyApp"
#     ManagedBy = "terraform"
#   }
#
#   additional_tags = {
#     Purpose = "Backend Servers"
#     Team    = "Platform"
#   }
#
#   depends_on = [module.compute]
# }

# Example 3: Conditional Elastic IP Creation
# module "conditional_eip" {
#   count  = var.enable_elastic_ip ? 1 : 0
#   source = "./modules/eip"
#
#   environment             = var.environment
#   name_prefix             = "myapp-${var.environment}"
#   eip_count               = var.instance_count
#   associate_to_instances  = true
#   instance_ids            = module.compute.instance_ids
#
#   tags = local.common_tags
# }

# Example 4: Multiple EIP Modules for Different Purposes
# module "web_eip" {
#   source = "./modules/eip"
#
#   environment             = "prod"
#   name_prefix             = "myapp-prod-web"
#   eip_count               = 2
#   associate_to_instances  = true
#   instance_ids            = module.web_servers.instance_ids
#
#   additional_tags = {
#     Tier = "Web"
#   }
#
#   tags = local.common_tags
# }
#
# module "api_eip" {
#   source = "./modules/eip"
#
#   environment             = "prod"
#   name_prefix             = "myapp-prod-api"
#   eip_count               = 3
#   associate_to_instances  = true
#   instance_ids            = module.api_servers.instance_ids
#
#   additional_tags = {
#     Tier = "API"
#   }
#
#   tags = local.common_tags
# }
