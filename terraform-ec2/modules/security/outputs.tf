output "backend_security_group_id" {
  description = "ID of the backend security group"
  value       = aws_security_group.backend.id
}

output "database_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.database.id
}

output "cache_security_group_id" {
  description = "ID of the cache security group"
  value       = aws_security_group.cache.id
}

output "backend_security_group_name" {
  description = "Name of the backend security group"
  value       = aws_security_group.backend.name
}

output "database_security_group_name" {
  description = "Name of the database security group"
  value       = aws_security_group.database.name
}

output "cache_security_group_name" {
  description = "Name of the cache security group"
  value       = aws_security_group.cache.name
}

output "public_nacl_id" {
  description = "ID of the public subnet NACL"
  value       = length(var.public_subnet_ids) > 0 ? aws_network_acl.public[0].id : null
}

output "private_nacl_id" {
  description = "ID of the private subnet NACL"
  value       = length(var.private_subnet_ids) > 0 ? aws_network_acl.private[0].id : null
}
