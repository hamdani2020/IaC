# Winno8 AWS Infrastructure - Terraform

This directory contains the Terraform infrastructure as code for deploying Winno8 on AWS.

## Prerequisites

Before you begin, ensure you have:

1. **Terraform** installed (version >= 1.6.0)
   ```bash
   terraform version
   ```

2. **AWS CLI** configured with appropriate credentials
   ```bash
   aws configure
   ```

3. **S3 Bucket** for Terraform state storage
   - Bucket name: `winno8-terraform-state`
   - Region: `eu-west-1`
   - Versioning enabled
   - Encryption enabled

## Project Structure

```
terraform/
├── main.tf              # Root module orchestration
├── variables.tf         # Input variable declarations
├── outputs.tf           # Output value declarations
├── versions.tf          # Provider version constraints
├── backend.tf           # Remote state configuration
├── terraform.tfvars     # Development environment values
├── modules/             # Reusable Terraform modules
│   ├── networking/      # VPC, subnets, routing
│   ├── security/        # Security groups, NACLs
│   ├── compute/         # EC2 instances
│   ├── database/        # RDS PostgreSQL
│   ├── cache/           # ElastiCache Redis
│   ├── storage/         # S3 buckets
│   ├── dns/             # Route 53
│   ├── secrets/         # Secrets Manager
│   ├── iam/             # IAM roles and policies
│   └── amplify/         # AWS Amplify
└── environments/        # Environment-specific configurations
    ├── dev/
    ├── staging/
    └── prod/
```

## Initial Setup

### 1. Create S3 Bucket for Terraform State

Before initializing Terraform, create the S3 bucket for state storage:

```bash
aws s3api create-bucket \
  --bucket winno8-terraform-state \
  --region eu-west-1 \
  --create-bucket-configuration LocationConstraint=eu-west-1

aws s3api put-bucket-versioning \
  --bucket winno8-terraform-state \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket winno8-terraform-state \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'
```

### 2. Configure Variables

Edit `terraform.tfvars` to set your environment-specific values:

```hcl
# Required values
ec2_key_name    = "your-ssh-key-name"
domain_name     = "yourdomain.com"

# Optional: Enable Amplify
amplify_enabled        = true
amplify_repository_url = "https://github.com/your-org/your-repo"
amplify_access_token   = "your-github-token"
```

### 3. Initialize Terraform

Initialize Terraform to download providers and configure the backend:

```bash
cd terraform
terraform init
```

### 4. Validate Configuration

Validate the Terraform configuration:

```bash
terraform validate
```

### 5. Format Code

Format all Terraform files:

```bash
terraform fmt -recursive
```

## Deployment

### Plan Changes

Review the planned infrastructure changes:

```bash
terraform plan
```

### Apply Changes

Deploy the infrastructure:

```bash
terraform apply
```

Review the plan and type `yes` to confirm.

### View Outputs

After deployment, view the outputs:

```bash
terraform output
```

## Module Development

Each module follows this structure:

```
module-name/
├── main.tf           # Resource definitions
├── variables.tf      # Input variables
├── outputs.tf        # Output values
└── README.md         # Module documentation
```

### Creating a New Module

1. Create module directory: `mkdir -p modules/module-name`
2. Create required files: `main.tf`, `variables.tf`, `outputs.tf`, `README.md`
3. Define resources in `main.tf`
4. Document inputs in `variables.tf` with descriptions and types
5. Export values in `outputs.tf`
6. Document usage in `README.md`

## Environment Management

### Development Environment

Use the default `terraform.tfvars` for development:

```bash
terraform plan
terraform apply
```

### Staging/Production Environments

Use environment-specific variable files:

```bash
# Staging
terraform plan -var-file="environments/staging/terraform.tfvars"
terraform apply -var-file="environments/staging/terraform.tfvars"

# Production
terraform plan -var-file="environments/prod/terraform.tfvars"
terraform apply -var-file="environments/prod/terraform.tfvars"
```

## State Management

### View State

```bash
terraform state list
terraform state show <resource>
```

### Import Existing Resources

```bash
terraform import <resource_type>.<resource_name> <resource_id>
```

### Remove Resources from State

```bash
terraform state rm <resource>
```

## Troubleshooting

### State Lock Issues

If state is locked, wait for the lock to release or force unlock:

```bash
terraform force-unlock <lock-id>
```

### Provider Issues

Update providers:

```bash
terraform init -upgrade
```

### Validation Errors

Check syntax and validate:

```bash
terraform fmt -check
terraform validate
```

## Cleanup

### Destroy Infrastructure

To destroy all infrastructure (use with caution):

```bash
terraform destroy
```

For specific resources:

```bash
terraform destroy -target=module.compute
```

## Best Practices

1. **Always run `terraform plan`** before `apply`
2. **Use version control** for all Terraform code
3. **Never commit secrets** to version control
4. **Use separate state files** for different environments
5. **Enable state locking** to prevent concurrent modifications
6. **Tag all resources** for organization and cost tracking
7. **Use modules** for reusability and maintainability
8. **Document changes** in commit messages
9. **Test in dev** before deploying to production
10. **Review security groups** regularly

## Security Considerations

- Store sensitive values in AWS Secrets Manager
- Use IAM roles instead of access keys
- Enable encryption for all data stores
- Restrict security group rules to specific IPs
- Enable CloudTrail for audit logging
- Use MFA for production deployments
- Regularly review IAM permissions

## Cost Optimization

### Development
- Use t3.micro instances
- Single-AZ deployments
- Disable unnecessary features
- Stop instances when not in use

### Production
- Use Reserved Instances or Savings Plans
- Enable autoscaling
- Use lifecycle policies for S3
- Monitor and right-size resources

## Support

For issues or questions:
1. Check the module README files
2. Review AWS documentation
3. Check Terraform documentation
4. Contact the DevOps team

## References

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
