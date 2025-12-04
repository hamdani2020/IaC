output "app_id" {
  description = "Amplify app ID"
  value       = aws_amplify_app.frontend.id
}

output "app_arn" {
  description = "Amplify app ARN"
  value       = aws_amplify_app.frontend.arn
}

output "default_domain" {
  description = "Default Amplify domain"
  value       = aws_amplify_app.frontend.default_domain
}

output "app_url" {
  description = "Application URL"
  value       = "https://${var.branch_name}.${aws_amplify_app.frontend.default_domain}"
}

output "branch_name" {
  description = "Deployed branch name"
  value       = aws_amplify_branch.main.branch_name
}

output "custom_domain" {
  description = "Custom domain (if configured)"
  value       = var.custom_domain != "" ? aws_amplify_domain_association.custom[0].domain_name : ""
}
