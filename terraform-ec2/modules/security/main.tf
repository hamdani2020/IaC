# Security Groups for Winno8 Infrastructure

locals {
  name_prefix = "winno8-${var.environment}"

  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Module      = "security"
    }
  )
}

# Backend Security Group
resource "aws_security_group" "backend" {
  name        = "${local.name_prefix}-backend-sg"
  description = "Security group for backend EC2 instances"
  vpc_id      = var.vpc_id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-backend-sg"
    }
  )
}

# Backend Security Group Rules - Ingress
resource "aws_security_group_rule" "backend_ssh" {
  count = length(var.allowed_ssh_cidr_blocks) > 0 ? 1 : 0

  description       = "Allow SSH from allowed IPs"
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.allowed_ssh_cidr_blocks
  security_group_id = aws_security_group.backend.id
}

resource "aws_security_group_rule" "backend_app" {
  description       = "Allow application traffic on backend port"
  type              = "ingress"
  from_port         = var.backend_port
  to_port           = var.backend_port
  protocol          = "tcp"
  cidr_blocks       = var.allowed_backend_cidr_blocks
  security_group_id = aws_security_group.backend.id
}

resource "aws_security_group_rule" "backend_http" {
  description       = "Allow HTTP traffic"
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = var.allowed_backend_cidr_blocks
  security_group_id = aws_security_group.backend.id
}

resource "aws_security_group_rule" "backend_https" {
  description       = "Allow HTTPS traffic"
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = var.allowed_backend_cidr_blocks
  security_group_id = aws_security_group.backend.id
}

# Backend Security Group Rules - Egress
resource "aws_security_group_rule" "backend_egress_all" {
  description       = "Allow all outbound traffic for external APIs, package updates, and AWS services"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.backend.id
}

# Database Security Group
resource "aws_security_group" "database" {
  name        = "${local.name_prefix}-database-sg"
  description = "Security group for RDS PostgreSQL database"
  vpc_id      = var.vpc_id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-database-sg"
    }
  )
}

# Database Security Group Rules - Ingress
resource "aws_security_group_rule" "database_from_backend" {
  description              = "Allow PostgreSQL traffic from backend security group"
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.backend.id
  security_group_id        = aws_security_group.database.id
}

# Database Security Group Rules - Egress (stateful responses only)
# No explicit egress rules needed - AWS allows stateful responses by default

# Cache Security Group
resource "aws_security_group" "cache" {
  name        = "${local.name_prefix}-cache-sg"
  description = "Security group for ElastiCache Redis"
  vpc_id      = var.vpc_id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-cache-sg"
    }
  )
}

# Cache Security Group Rules - Ingress
resource "aws_security_group_rule" "cache_from_backend" {
  description              = "Allow Redis traffic from backend security group"
  type                     = "ingress"
  from_port                = 6379
  to_port                  = 6379
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.backend.id
  security_group_id        = aws_security_group.cache.id
}

# Cache Security Group Rules - Egress (stateful responses only)
# No explicit egress rules needed - AWS allows stateful responses by default

# Network ACLs for subnet-level security

# Public Subnet NACL
resource "aws_network_acl" "public" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  vpc_id     = var.vpc_id
  subnet_ids = var.public_subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-public-nacl"
    }
  )
}

# Public NACL Rules - Ingress
resource "aws_network_acl_rule" "public_ingress_http" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "public_ingress_https" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "public_ingress_ssh" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 120
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 22
  to_port        = 22
}

resource "aws_network_acl_rule" "public_ingress_app_port" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 130
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = var.backend_port
  to_port        = var.backend_port
}

resource "aws_network_acl_rule" "public_ingress_ephemeral" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 140
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# Public NACL Rules - Egress
resource "aws_network_acl_rule" "public_egress_http" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 100
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "public_egress_https" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 110
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "public_egress_ephemeral" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 120
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "public_egress_postgres" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 130
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 5432
  to_port        = 5432
}

resource "aws_network_acl_rule" "public_egress_redis" {
  count = length(var.public_subnet_ids) > 0 ? 1 : 0

  network_acl_id = aws_network_acl.public[0].id
  rule_number    = 140
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 6379
  to_port        = 6379
}

# Private Subnet NACL
resource "aws_network_acl" "private" {
  count = length(var.private_subnet_ids) > 0 ? 1 : 0

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-private-nacl"
    }
  )
}

# Private NACL Rules - Ingress (allow traffic from public subnets only)
resource "aws_network_acl_rule" "private_ingress_from_public" {
  count = length(var.private_subnet_ids) > 0 && length(var.public_subnet_cidrs) > 0 ? length(var.public_subnet_cidrs) : 0

  network_acl_id = aws_network_acl.private[0].id
  rule_number    = 100 + count.index * 10
  egress         = false
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = var.public_subnet_cidrs[count.index]
}

# Private NACL Rules - Egress (allow traffic to public subnets only)
resource "aws_network_acl_rule" "private_egress_to_public" {
  count = length(var.private_subnet_ids) > 0 && length(var.public_subnet_cidrs) > 0 ? length(var.public_subnet_cidrs) : 0

  network_acl_id = aws_network_acl.private[0].id
  rule_number    = 100 + count.index * 10
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = var.public_subnet_cidrs[count.index]
}
