output "zone_id" {
  description = "Route 53 hosted zone ID"
  value       = local.zone_id
}

output "zone_arn" {
  description = "Route 53 hosted zone ARN"
  value       = var.create_hosted_zone ? aws_route53_zone.main[0].arn : data.aws_route53_zone.existing[0].arn
}

output "name_servers" {
  description = "Name servers for domain delegation (update these at your domain registrar)"
  value       = var.create_hosted_zone ? aws_route53_zone.main[0].name_servers : data.aws_route53_zone.existing[0].name_servers
}

output "domain_name" {
  description = "Primary domain name"
  value       = var.domain_name
}

output "backend_api_fqdn" {
  description = "Fully qualified domain name for backend API"
  value       = length(var.backend_elastic_ips) > 0 ? (var.api_subdomain != "" ? "${var.api_subdomain}.${var.domain_name}" : var.domain_name) : ""
}

output "frontend_fqdn" {
  description = "Fully qualified domain name for frontend"
  value       = var.amplify_default_domain != "" ? (var.frontend_subdomain != "" ? "${var.frontend_subdomain}.${var.domain_name}" : var.domain_name) : ""
}

output "assets_fqdn" {
  description = "Fully qualified domain name for S3 assets"
  value       = var.s3_bucket_domain != "" && var.assets_subdomain != "" ? "${var.assets_subdomain}.${var.domain_name}" : ""
}

output "health_check_id" {
  description = "Route 53 health check ID (if enabled)"
  value       = var.enable_health_checks && length(var.backend_elastic_ips) > 0 ? aws_route53_health_check.backend_api[0].id : ""
}

output "health_check_alarm_arn" {
  description = "CloudWatch alarm ARN for health check (if enabled)"
  value       = var.enable_health_checks && length(var.backend_elastic_ips) > 0 ? aws_cloudwatch_metric_alarm.health_check_failed[0].arn : ""
}
