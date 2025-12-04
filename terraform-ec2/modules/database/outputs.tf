output "db_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.postgres.id
}

output "db_instance_arn" {
  description = "ARN of the RDS instance"
  value       = aws_db_instance.postgres.arn
}

output "endpoint" {
  description = "Database connection endpoint (hostname:port)"
  value       = aws_db_instance.postgres.endpoint
}

output "address" {
  description = "Database hostname"
  value       = aws_db_instance.postgres.address
}

output "port" {
  description = "Database port"
  value       = aws_db_instance.postgres.port
}

output "database_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.postgres.db_name
}

output "master_username" {
  description = "Master username for database access"
  value       = aws_db_instance.postgres.username
  sensitive   = true
}

output "master_password_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the master password (when RDS-managed)"
  value       = var.manage_master_user_password ? aws_db_instance.postgres.master_user_secret[0].secret_arn : var.master_password_secret_arn
}

output "db_subnet_group_id" {
  description = "ID of the DB subnet group"
  value       = aws_db_subnet_group.postgres.id
}

output "db_subnet_group_arn" {
  description = "ARN of the DB subnet group"
  value       = aws_db_subnet_group.postgres.arn
}

output "db_parameter_group_id" {
  description = "ID of the DB parameter group"
  value       = aws_db_parameter_group.postgres.id
}

output "db_parameter_group_arn" {
  description = "ARN of the DB parameter group"
  value       = aws_db_parameter_group.postgres.arn
}

output "availability_zone" {
  description = "Availability zone of the RDS instance"
  value       = aws_db_instance.postgres.availability_zone
}

output "multi_az" {
  description = "Whether the RDS instance is Multi-AZ"
  value       = aws_db_instance.postgres.multi_az
}

output "engine_version_actual" {
  description = "Running engine version of the database"
  value       = aws_db_instance.postgres.engine_version_actual
}

output "resource_id" {
  description = "RDS resource ID (for CloudWatch metrics)"
  value       = aws_db_instance.postgres.resource_id
}
