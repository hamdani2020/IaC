# Amplify App Resource
resource "aws_amplify_app" "frontend" {
  name       = var.app_name
  repository = var.repository_url
  platform   = var.platform

  # OAuth token for repository access
  access_token = var.access_token

  # Build specification for React + Vite
  build_spec = <<-EOT
    version: 1
    frontend:
      phases:
        preBuild:
          commands:
            - npm ci
        build:
          commands:
            - npm run build
      artifacts:
        baseDirectory: dist
        files:
          - '**/*'
      cache:
        paths:
          - node_modules/**/*
  EOT

  # Environment variables for build
  environment_variables = var.environment_variables

  # Enable auto branch creation if specified
  enable_auto_branch_creation = var.enable_auto_branch_creation
  enable_branch_auto_deletion = var.enable_branch_auto_deletion

  # Custom rules for SPA routing
  custom_rule {
    source = "/<*>"
    status = "404"
    target = "/index.html"
  }

  tags = merge(
    var.tags,
    {
      Name   = var.app_name
      Module = "amplify"
    }
  )
}

# Amplify Branch for deployment
resource "aws_amplify_branch" "main" {
  app_id      = aws_amplify_app.frontend.id
  branch_name = var.branch_name

  # Enable automatic builds on push
  enable_auto_build = var.enable_branch_auto_build

  # Framework detection
  framework = var.framework

  # Environment variables can be overridden at branch level if needed
  environment_variables = var.environment_variables

  tags = merge(
    var.tags,
    {
      Name   = "${var.app_name}-${var.branch_name}"
      Module = "amplify"
    }
  )
}

# Custom domain association (optional)
resource "aws_amplify_domain_association" "custom" {
  count = var.custom_domain != "" ? 1 : 0

  app_id      = aws_amplify_app.frontend.id
  domain_name = var.custom_domain

  # Subdomain settings
  sub_domain {
    branch_name = aws_amplify_branch.main.branch_name
    prefix      = ""
  }

  # Optional www subdomain
  sub_domain {
    branch_name = aws_amplify_branch.main.branch_name
    prefix      = "www"
  }

  # Wait for DNS verification
  wait_for_verification = true
}
