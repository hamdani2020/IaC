# EC2 Backend IAM Role
# This role is attached to backend EC2 instances via instance profile

# Trust policy allowing EC2 service to assume this role
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# EC2 backend IAM role
resource "aws_iam_role" "ec2_backend" {
  name               = "winno8-${var.environment}-ec2-backend-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = merge(
    var.tags,
    {
      Name   = "winno8-${var.environment}-ec2-backend-role"
      Module = "iam"
    }
  )
}

# Attach AWS managed policy for SSM Session Manager access
resource "aws_iam_role_policy_attachment" "ec2_backend_ssm" {
  role       = aws_iam_role.ec2_backend.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach AWS managed policy for CloudWatch agent
resource "aws_iam_role_policy_attachment" "ec2_backend_cloudwatch" {
  role       = aws_iam_role.ec2_backend.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Instance profile for EC2 instances
resource "aws_iam_instance_profile" "ec2_backend" {
  name = "winno8-${var.environment}-ec2-backend-profile"
  role = aws_iam_role.ec2_backend.name

  tags = merge(
    var.tags,
    {
      Name   = "winno8-${var.environment}-ec2-backend-profile"
      Module = "iam"
    }
  )
}

# Custom IAM Policy for S3 Access
# Allows backend instances to read/write objects to S3 buckets

data "aws_iam_policy_document" "s3_access" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  # Allow object operations (get, put, delete)
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      for arn in var.s3_bucket_arns :
      endswith(arn, "/*") ? arn : "${arn}/*"
    ]
  }

  # Allow bucket listing
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      for arn in var.s3_bucket_arns :
      endswith(arn, "/*") ? trimsuffix(arn, "/*") : arn
    ]
  }
}

resource "aws_iam_policy" "s3_access" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  name        = "winno8-${var.environment}-s3-access-policy"
  description = "Allows EC2 backend instances to access S3 buckets for object storage"
  policy      = data.aws_iam_policy_document.s3_access[0].json

  tags = merge(
    var.tags,
    {
      Name   = "winno8-${var.environment}-s3-access-policy"
      Module = "iam"
    }
  )
}

resource "aws_iam_role_policy_attachment" "ec2_backend_s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  role       = aws_iam_role.ec2_backend.name
  policy_arn = aws_iam_policy.s3_access[0].arn
}

# Custom IAM Policy for Secrets Manager Access
# Allows backend instances to read secrets for database credentials and application secrets

data "aws_iam_policy_document" "secrets_access" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = var.secrets_arns
  }
}

resource "aws_iam_policy" "secrets_access" {
  count = length(var.secrets_arns) > 0 ? 1 : 0

  name        = "winno8-${var.environment}-secrets-access-policy"
  description = "Allows EC2 backend instances to read secrets from Secrets Manager"
  policy      = data.aws_iam_policy_document.secrets_access.json

  tags = merge(
    var.tags,
    {
      Name   = "winno8-${var.environment}-secrets-access-policy"
      Module = "iam"
    }
  )
}

resource "aws_iam_role_policy_attachment" "ec2_backend_secrets" {
  count = length(var.secrets_arns) > 0 ? 1 : 0

  role       = aws_iam_role.ec2_backend.name
  policy_arn = aws_iam_policy.secrets_access[0].arn
}

# RDS Enhanced Monitoring IAM Role (Optional)
# This role allows RDS to publish enhanced monitoring metrics to CloudWatch

# Trust policy allowing RDS monitoring service to assume this role
data "aws_iam_policy_document" "rds_monitoring_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# RDS enhanced monitoring IAM role
resource "aws_iam_role" "rds_monitoring" {
  count = var.enable_rds_monitoring_role ? 1 : 0

  name               = "winno8-${var.environment}-rds-monitoring-role"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume_role.json

  tags = merge(
    var.tags,
    {
      Name   = "winno8-${var.environment}-rds-monitoring-role"
      Module = "iam"
    }
  )
}

# Attach AWS managed policy for RDS enhanced monitoring
resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  count = var.enable_rds_monitoring_role ? 1 : 0

  role       = aws_iam_role.rds_monitoring[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}
