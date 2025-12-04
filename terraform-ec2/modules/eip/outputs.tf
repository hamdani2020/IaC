output "eip_ids" {
  description = "List of Elastic IP allocation IDs"
  value       = aws_eip.this[*].id
}

output "eip_public_ips" {
  description = "List of Elastic IP public addresses"
  value       = aws_eip.this[*].public_ip
}

output "eip_private_ips" {
  description = "List of private IPs associated with Elastic IPs"
  value       = aws_eip.this[*].private_ip
}

output "eip_association_ids" {
  description = "List of EIP association IDs"
  value       = var.associate_to_instances ? aws_eip_association.this[*].id : []
}

output "eip_public_dns" {
  description = "List of public DNS names for Elastic IPs"
  value       = aws_eip.this[*].public_dns
}
