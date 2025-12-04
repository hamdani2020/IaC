# ElastiCache Redis Module
# This module creates an ElastiCache Redis cluster with replication support

locals {
  name_prefix = "winno8-${var.environment}"

  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Module      = "cache"
    }
  )
}

# ElastiCache Subnet Group
# Groups private subnets for Redis cluster placement
resource "aws_elasticache_subnet_group" "redis" {
  name       = "${local.name_prefix}-redis-subnet-group"
  subnet_ids = var.subnet_ids

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-redis-subnet-group"
    }
  )
}

# ElastiCache Parameter Group
# Custom Redis configuration for memory and eviction policies
resource "aws_elasticache_parameter_group" "redis" {
  name   = "${local.name_prefix}-redis-params"
  family = var.parameter_group_family

  # Memory management parameters
  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  # Timeout for idle connections (5 minutes)
  parameter {
    name  = "timeout"
    value = "300"
  }

  # Enable keyspace notifications for expired keys
  parameter {
    name  = "notify-keyspace-events"
    value = "Ex"
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-redis-params"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# ElastiCache Replication Group
# Redis cluster with optional replication and automatic failover
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id = "${local.name_prefix}-redis"
  description          = "Redis cluster for ${var.environment} environment"

  # Engine configuration
  engine               = "redis"
  engine_version       = var.engine_version
  port                 = var.port
  parameter_group_name = aws_elasticache_parameter_group.redis.name

  # Node configuration
  node_type          = var.node_type
  num_cache_clusters = var.num_cache_nodes

  # Network configuration
  subnet_group_name  = aws_elasticache_subnet_group.redis.name
  security_group_ids = var.security_group_ids

  # High availability configuration
  automatic_failover_enabled = var.num_cache_nodes > 1 ? var.automatic_failover_enabled : false
  multi_az_enabled           = var.num_cache_nodes > 1 ? var.multi_az_enabled : false

  # Security configuration
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  auth_token                 = var.auth_token_enabled && var.transit_encryption_enabled ? var.auth_token : null

  # Backup configuration
  snapshot_retention_limit = var.snapshot_retention_limit
  snapshot_window          = var.snapshot_window

  # Maintenance configuration
  maintenance_window     = var.maintenance_window
  notification_topic_arn = var.notification_topic_arn != "" ? var.notification_topic_arn : null
  apply_immediately      = var.apply_immediately

  # Auto minor version upgrade
  auto_minor_version_upgrade = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-redis"
    }
  )

  lifecycle {
    ignore_changes = [
      num_cache_clusters,
    ]
  }
}
