# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  count = var.create_hosted_zone ? 1 : 0

  name = var.domain_name

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-hosted-zone"
      Environment = var.environment
      Module      = "dns"
    }
  )
}

# Data source for existing hosted zone (if not creating new one)
data "aws_route53_zone" "existing" {
  count = var.create_hosted_zone ? 0 : 1

  name         = var.domain_name
  private_zone = false
}

# Local values for zone ID
locals {
  zone_id = var.create_hosted_zone ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.existing[0].zone_id
}

# A record for backend API (pointing to first Elastic IP)
resource "aws_route53_record" "backend_api" {
  count = length(var.backend_elastic_ips) > 0 ? 1 : 0

  zone_id = local.zone_id
  name    = var.api_subdomain != "" ? "${var.api_subdomain}.${var.domain_name}" : var.domain_name
  type    = "A"
  ttl     = 300
  records = [var.backend_elastic_ips[0]]
}

# CNAME record for Amplify frontend
resource "aws_route53_record" "amplify_frontend" {
  count = var.amplify_default_domain != "" ? 1 : 0

  zone_id = local.zone_id
  name    = var.frontend_subdomain != "" ? "${var.frontend_subdomain}.${var.domain_name}" : var.domain_name
  type    = "CNAME"
  ttl     = 300
  records = [var.amplify_default_domain]
}

# CNAME record for S3 assets (optional)
resource "aws_route53_record" "s3_assets" {
  count = var.s3_bucket_domain != "" && var.assets_subdomain != "" ? 1 : 0

  zone_id = local.zone_id
  name    = "${var.assets_subdomain}.${var.domain_name}"
  type    = "CNAME"
  ttl     = 300
  records = [var.s3_bucket_domain]
}

# Health check for backend API (optional)
resource "aws_route53_health_check" "backend_api" {
  count = var.enable_health_checks && length(var.backend_elastic_ips) > 0 ? 1 : 0

  ip_address        = var.backend_elastic_ips[0]
  port              = var.health_check_port
  type              = "HTTP"
  resource_path     = var.health_check_path
  failure_threshold = 3
  request_interval  = 30

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-backend-health-check"
      Environment = var.environment
      Module      = "dns"
    }
  )
}

# CloudWatch alarm for health check failures (optional)
resource "aws_cloudwatch_metric_alarm" "health_check_failed" {
  count = var.enable_health_checks && length(var.backend_elastic_ips) > 0 ? 1 : 0

  alarm_name          = "winno8-${var.environment}-backend-health-check-failed"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "HealthCheckStatus"
  namespace           = "AWS/Route53"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "This metric monitors backend API health check status"
  treat_missing_data  = "breaching"

  dimensions = {
    HealthCheckId = aws_route53_health_check.backend_api[0].id
  }

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-health-check-alarm"
      Environment = var.environment
      Module      = "dns"
    }
  )
}
