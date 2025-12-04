# Elastic IP Module Migration Guide

## Overview

The Elastic IP resources have been extracted from the `compute` module into a dedicated, reusable `eip` module. This provides better separation of concerns and allows for more flexible EIP management.

## What Changed

### New Module Created
- **Location**: `modules/eip/`
- **Files**:
  - `main.tf` - EIP resource definitions
  - `variables.tf` - Module input variables
  - `outputs.tf` - Module outputs
  - `README.md` - Documentation
  - `examples.tf` - Usage examples

### Compute Module Updates
- **Removed**: `aws_eip` and `aws_eip_association` resources
- **Removed**: `associate_elastic_ip` variable
- **Removed**: `elastic_ips` and `elastic_ip_allocation_ids` outputs

### Root Module Updates
- **Added**: New `eip` module block in `main.tf`
- **Updated**: `outputs.tf` to reference the new EIP module
- **Unchanged**: `variables.tf` (still uses `ec2_associate_elastic_ip`)

## Migration Steps

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Import Existing State (if applicable)
If you have existing Elastic IPs, you'll need to move them in the state:

```bash
# List current EIP resources
terraform state list | grep aws_eip

# Move each EIP to the new module
terraform state mv 'module.compute.aws_eip.backend[0]' 'module.eip[0].aws_eip.this[0]'
terraform state mv 'module.compute.aws_eip_association.backend[0]' 'module.eip[0].aws_eip_association.this[0]'

# Repeat for each instance (adjust index as needed)
```

### 3. Plan and Apply
```bash
terraform plan
terraform apply
```

## Usage Examples

### Current Implementation (in main.tf)
```hcl
module "eip" {
  count  = var.ec2_associate_elastic_ip ? 1 : 0
  source = "./modules/eip"

  environment             = var.environment
  name_prefix             = local.name_prefix
  eip_count               = var.ec2_instance_count
  associate_to_instances  = true
  instance_ids            = module.compute.instance_ids

  tags = local.common_tags

  additional_tags = {
    Purpose = "Backend Instances"
  }

  depends_on = [module.compute]
}
```

### Standalone EIP Usage
```hcl
module "nat_eip" {
  source = "./modules/eip"

  environment  = "prod"
  name_prefix  = "myapp-nat"
  eip_count    = 2

  tags = local.common_tags

  additional_tags = {
    Purpose = "NAT Gateway"
  }
}
```

## Benefits

1. **Reusability**: EIP module can be used for NAT Gateways, Load Balancers, or any other use case
2. **Flexibility**: Create EIPs with or without instance associations
3. **Separation of Concerns**: Compute module focuses on EC2 instances only
4. **Better Testing**: EIP logic can be tested independently
5. **Cleaner Code**: Smaller, more focused modules

## Outputs Reference

### Before (from compute module)
```hcl
module.compute.elastic_ips
module.compute.elastic_ip_allocation_ids
```

### After (from eip module)
```hcl
module.eip[0].eip_public_ips
module.eip[0].eip_ids
module.eip[0].eip_private_ips
module.eip[0].eip_association_ids
module.eip[0].eip_public_dns
```

## Rollback Plan

If you need to rollback:

1. Revert changes to `main.tf`, `outputs.tf`, and `modules/compute/`
2. Run `terraform init`
3. Move state back: `terraform state mv 'module.eip[0].aws_eip.this[0]' 'module.compute.aws_eip.backend[0]'`
4. Run `terraform plan` to verify
