output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = aws_instance.backend[*].id
}

output "instance_private_ips" {
  description = "List of private IP addresses of backend instances"
  value       = aws_instance.backend[*].private_ip
}

output "instance_public_ips" {
  description = "List of public IP addresses of backend instances (if not using Elastic IPs)"
  value       = aws_instance.backend[*].public_ip
}



output "instance_availability_zones" {
  description = "List of availability zones where instances are deployed"
  value       = aws_instance.backend[*].availability_zone
}

output "instance_ami_id" {
  description = "AMI ID used for the instances"
  value       = data.aws_ami.amazon_linux_2023.id
}
