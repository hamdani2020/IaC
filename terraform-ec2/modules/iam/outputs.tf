output "ec2_backend_role_arn" {
  description = "ARN of EC2 backend IAM role"
  value       = aws_iam_role.ec2_backend.arn
}

output "ec2_backend_role_name" {
  description = "Name of EC2 backend IAM role"
  value       = aws_iam_role.ec2_backend.name
}

output "ec2_backend_instance_profile_name" {
  description = "Name of EC2 backend instance profile"
  value       = aws_iam_instance_profile.ec2_backend.name
}

output "ec2_backend_instance_profile_arn" {
  description = "ARN of EC2 backend instance profile"
  value       = aws_iam_instance_profile.ec2_backend.arn
}

output "rds_monitoring_role_arn" {
  description = "ARN of RDS monitoring role"
  value       = var.enable_rds_monitoring_role ? aws_iam_role.rds_monitoring[0].arn : ""
}
