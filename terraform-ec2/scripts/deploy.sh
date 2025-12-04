#!/bin/bash
# Script to deploy infrastructure to a specific environment

set -e

# Get script directory and navigate to terraform root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

ENVIRONMENT=${1:-dev}
VALID_ENVS=("dev" "staging" "prod")

# Validate environment
if [[ ! " ${VALID_ENVS[@]} " =~ " ${ENVIRONMENT} " ]]; then
    echo "Error: Invalid environment '$ENVIRONMENT'"
    echo "Valid environments: ${VALID_ENVS[*]}"
    exit 1
fi

echo "Deploying to $ENVIRONMENT environment..."
echo ""

# Set variable file path
VAR_FILE="environments/$ENVIRONMENT/terraform.tfvars"

# Check if variable file exists
if [ ! -f "$VAR_FILE" ]; then
    echo "Error: Variable file not found: $VAR_FILE"
    exit 1
fi

echo "Using variable file: $VAR_FILE"
echo ""

# Format code
echo "Formatting Terraform code..."
terraform fmt -recursive
echo "Code formatted"
echo ""

# Validate configuration
echo "Validating configuration..."
terraform validate
echo "Configuration valid"
echo ""

# Plan changes
echo "Planning infrastructure changes..."
terraform plan -var-file="$VAR_FILE" -out=tfplan
echo ""

# Confirm deployment
read -p "Do you want to apply these changes? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Deployment cancelled"
    rm -f tfplan
    exit 0
fi

# Apply changes
echo ""
echo "Applying changes..."
terraform apply tfplan

# Clean up plan file
rm -f tfplan

echo ""
echo "Deployment to $ENVIRONMENT complete!"
echo ""
echo "View outputs:"
echo "  terraform output"
