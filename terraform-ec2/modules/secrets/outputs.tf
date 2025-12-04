output "rds_master_password_secret_arn" {
  description = "ARN of the RDS master password secret"
  value       = aws_secretsmanager_secret.rds_master_password.arn
}

output "rds_master_password_secret_name" {
  description = "Name of the RDS master password secret"
  value       = aws_secretsmanager_secret.rds_master_password.name
}

output "rds_master_password_secret_id" {
  description = "ID of the RDS master password secret"
  value       = aws_secretsmanager_secret.rds_master_password.id
}

output "rds_master_password" {
  description = "RDS master password (sensitive)"
  value       = random_password.rds_master_password.result
  sensitive   = true
}

output "redis_auth_token_secret_arn" {
  description = "ARN of the Redis auth token secret (empty if not enabled)"
  value       = var.enable_redis_auth ? aws_secretsmanager_secret.redis_auth_token[0].arn : ""
}

output "redis_auth_token_secret_name" {
  description = "Name of the Redis auth token secret (empty if not enabled)"
  value       = var.enable_redis_auth ? aws_secretsmanager_secret.redis_auth_token[0].name : ""
}

output "redis_auth_token" {
  description = "Redis auth token (sensitive, empty if not enabled)"
  value       = var.enable_redis_auth ? random_password.redis_auth_token[0].result : ""
  sensitive   = true
}

output "app_secrets_arn" {
  description = "ARN of the application secrets"
  value       = aws_secretsmanager_secret.app_secrets.arn
}

output "app_secrets_name" {
  description = "Name of the application secrets"
  value       = aws_secretsmanager_secret.app_secrets.name
}

output "app_secrets_id" {
  description = "ID of the application secrets"
  value       = aws_secretsmanager_secret.app_secrets.id
}

output "all_secret_arns" {
  description = "List of all secret ARNs for IAM policy attachment"
  value = concat(
    [aws_secretsmanager_secret.rds_master_password.arn],
    var.enable_redis_auth ? [aws_secretsmanager_secret.redis_auth_token[0].arn] : [],
    [aws_secretsmanager_secret.app_secrets.arn]
  )
}
