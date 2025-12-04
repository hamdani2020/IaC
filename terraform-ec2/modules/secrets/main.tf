# Random password for RDS master password
resource "random_password" "rds_master_password" {
  length  = 32
  special = true
  # Exclude characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Secrets Manager secret for RDS master password
resource "aws_secretsmanager_secret" "rds_master_password" {
  name        = "${var.secret_name_prefix}/${var.environment}/rds/master-password"
  description = "RDS PostgreSQL master password for ${var.environment} environment"

  kms_key_id = var.kms_key_id != "" ? var.kms_key_id : null

  recovery_window_in_days = var.recovery_window_days

  tags = merge(
    var.tags,
    {
      Name        = "${var.secret_name_prefix}-${var.environment}-rds-master-password"
      Environment = var.environment
      Service     = "rds"
      ManagedBy   = "terraform"
    }
  )
}

# Secret version for RDS master password
resource "aws_secretsmanager_secret_version" "rds_master_password" {
  secret_id = aws_secretsmanager_secret.rds_master_password.id
  secret_string = jsonencode({
    username = "postgres"
    password = random_password.rds_master_password.result
    engine   = "postgres"
  })
}

# Random password for Redis auth token (optional)
resource "random_password" "redis_auth_token" {
  count = var.enable_redis_auth ? 1 : 0

  length  = 32
  special = true
  # Redis AUTH token has specific character requirements
  override_special = "!&#$^<>-"
}

# Secrets Manager secret for Redis auth token (optional)
resource "aws_secretsmanager_secret" "redis_auth_token" {
  count = var.enable_redis_auth ? 1 : 0

  name        = "${var.secret_name_prefix}/${var.environment}/redis/auth-token"
  description = "Redis AUTH token for ${var.environment} environment"

  kms_key_id = var.kms_key_id != "" ? var.kms_key_id : null

  recovery_window_in_days = var.recovery_window_days

  tags = merge(
    var.tags,
    {
      Name        = "${var.secret_name_prefix}-${var.environment}-redis-auth-token"
      Environment = var.environment
      Service     = "redis"
      ManagedBy   = "terraform"
    }
  )
}

# Secret version for Redis auth token (optional)
resource "aws_secretsmanager_secret_version" "redis_auth_token" {
  count = var.enable_redis_auth ? 1 : 0

  secret_id = aws_secretsmanager_secret.redis_auth_token[0].id
  secret_string = jsonencode({
    auth_token = random_password.redis_auth_token[0].result
  })
}

# Secrets Manager secret for application secrets
resource "aws_secretsmanager_secret" "app_secrets" {
  name        = "${var.secret_name_prefix}/${var.environment}/app/secrets"
  description = "Application secrets (API keys, tokens) for ${var.environment} environment"

  kms_key_id = var.kms_key_id != "" ? var.kms_key_id : null

  recovery_window_in_days = var.recovery_window_days

  tags = merge(
    var.tags,
    {
      Name        = "${var.secret_name_prefix}-${var.environment}-app-secrets"
      Environment = var.environment
      Service     = "application"
      ManagedBy   = "terraform"
    }
  )
}

