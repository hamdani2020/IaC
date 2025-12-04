# DB Subnet Group
resource "aws_db_subnet_group" "postgres" {
  name        = "winno8-${var.environment}-db-subnet-group"
  description = "Database subnet group for Winno8 ${var.environment} environment"
  subnet_ids  = var.subnet_ids

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-db-subnet-group"
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "database"
    }
  )
}

# DB Parameter Group
resource "aws_db_parameter_group" "postgres" {
  name        = "winno8-${var.environment}-postgres15"
  family      = "postgres15"
  description = "Custom parameter group for Winno8 ${var.environment} PostgreSQL 15"

  # Connection settings (requires reboot)
  parameter {
    name         = "max_connections"
    value        = var.environment == "prod" ? "200" : "100"
    apply_method = "pending-reboot"
  }

  # Memory settings (requires reboot)
  parameter {
    name         = "shared_buffers"
    value        = "{DBInstanceClassMemory/32768}"
    apply_method = "pending-reboot"
  }

  parameter {
    name         = "effective_cache_size"
    value        = "{DBInstanceClassMemory/16384}"
    apply_method = "pending-reboot"
  }

  # Query optimization (dynamic)
  parameter {
    name         = "random_page_cost"
    value        = "1.1"
    apply_method = "immediate"
  }

  # Logging (dynamic)
  parameter {
    name         = "log_min_duration_statement"
    value        = var.environment == "prod" ? "1000" : "500"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_connections"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_disconnections"
    value        = "1"
    apply_method = "immediate"
  }

  # Timezone (requires reboot)
  parameter {
    name         = "timezone"
    value        = "UTC"
    apply_method = "pending-reboot"
  }

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-postgres15"
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "database"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "postgres" {
  identifier = "winno8-${var.environment}-postgres"

  # Engine configuration
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class
  db_name        = var.database_name
  username       = var.master_username
  port           = 5432

  # Password management
  manage_master_user_password = var.manage_master_user_password
  password                    = var.manage_master_user_password ? null : (var.master_password_secret_arn != "" ? null : null)

  # Storage configuration
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage > 0 ? var.max_allocated_storage : null
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.kms_key_id != "" ? var.kms_key_id : null

  # Network configuration
  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = var.security_group_ids
  publicly_accessible    = var.publicly_accessible
  multi_az               = var.multi_az

  # Parameter and option groups
  parameter_group_name = aws_db_parameter_group.postgres.name

  # Backup configuration
  backup_retention_period   = var.backup_retention_period
  backup_window             = var.backup_window
  maintenance_window        = var.maintenance_window
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.final_snapshot_identifier_prefix}-${var.environment}-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"

  # Monitoring
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  monitoring_interval             = var.enable_enhanced_monitoring ? var.monitoring_interval : 0
  monitoring_role_arn             = var.enable_enhanced_monitoring && var.monitoring_interval > 0 ? var.monitoring_role_arn : null

  # Performance Insights
  performance_insights_enabled          = var.enable_performance_insights
  performance_insights_retention_period = var.enable_performance_insights ? var.performance_insights_retention_period : null

  # Maintenance and updates
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  apply_immediately          = var.apply_immediately
  deletion_protection        = var.deletion_protection

  # Copy tags to snapshots
  copy_tags_to_snapshot = true

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-postgres"
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "database"
    }
  )

  lifecycle {
    ignore_changes = [
      final_snapshot_identifier,
      password
    ]
  }

  depends_on = [
    aws_db_subnet_group.postgres,
    aws_db_parameter_group.postgres
  ]
}
