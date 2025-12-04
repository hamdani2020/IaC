# Elastic IP Module

This module creates and manages AWS Elastic IP addresses with optional EC2 instance associations.

## Features

- Create multiple Elastic IPs
- Optional automatic association with EC2 instances
- Flexible tagging support
- VPC-scoped Elastic IPs

## Usage

### Basic Elastic IP Creation

```hcl
module "eip" {
  source = "./modules/eip"

  environment  = "prod"
  name_prefix  = "myapp-prod"
  eip_count    = 2

  tags = {
    Project   = "MyApp"
    ManagedBy = "terraform"
  }
}
```

### Elastic IP with Instance Association

```hcl
module "eip" {
  source = "./modules/eip"

  environment             = "prod"
  name_prefix             = "myapp-prod"
  eip_count               = 2
  associate_to_instances  = true
  instance_ids            = module.compute.instance_ids

  tags = {
    Project   = "MyApp"
    ManagedBy = "terraform"
  }

  additional_tags = {
    Purpose = "Backend Servers"
  }
}
```

### Standalone Elastic IPs (for NAT Gateway, etc.)

```hcl
module "nat_eip" {
  source = "./modules/eip"

  environment  = "prod"
  name_prefix  = "myapp-prod-nat"
  eip_count    = 2

  additional_tags = {
    Purpose = "NAT Gateway"
  }

  tags = local.common_tags
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| environment | Environment name (dev, staging, prod) | string | - | yes |
| name_prefix | Prefix for naming Elastic IP resources | string | - | yes |
| eip_count | Number of Elastic IPs to create | number | 1 | no |
| associate_to_instances | Whether to associate Elastic IPs to EC2 instances | bool | false | no |
| instance_ids | List of EC2 instance IDs to associate with Elastic IPs | list(string) | [] | no |
| tags | Common tags to apply to all resources | map(string) | {} | no |
| additional_tags | Additional tags specific to Elastic IPs | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| eip_ids | List of Elastic IP allocation IDs |
| eip_public_ips | List of Elastic IP public addresses |
| eip_private_ips | List of private IPs associated with Elastic IPs |
| eip_association_ids | List of EIP association IDs |
| eip_public_dns | List of public DNS names for Elastic IPs |

## Notes

- Elastic IPs are VPC-scoped (domain = "vpc")
- When `associate_to_instances` is true, the number of instance IDs must match `eip_count`
- Elastic IPs incur charges when not associated with running instances
- Maximum of 20 Elastic IPs per module instance (AWS default limit is 5 per region, can be increased)
