provider "aws" {
  region = var.aws_region
  # assume_role {
  #   role_arn     = "arn:aws:iam::${var.customer_account_id}:role/${var.customer_role_name}"
  #   session_name = "TerraformDeploymentSession"
  # }

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "test"
      ManagedBy   = "terraform"
    }
  }
}