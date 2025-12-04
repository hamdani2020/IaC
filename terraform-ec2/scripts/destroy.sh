#!/bin/bash
# Script to safely destroy infrastructure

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

echo "WARNING: This will destroy all infrastructure in $ENVIRONMENT environment!"
echo ""

# Set variable file path
VAR_FILE="environments/$ENVIRONMENT/terraform.tfvars"

# Check if variable file exists
if [ ! -f "$VAR_FILE" ]; then
    echo "Error: Variable file not found: $VAR_FILE"
    exit 1
fi

# Show what will be destroyed
echo "Planning destruction..."
terraform plan -destroy -var-file="$VAR_FILE"
echo ""

# Double confirmation for production
if [ "$ENVIRONMENT" = "prod" ]; then
    echo "PRODUCTION ENVIRONMENT DETECTED!"
    echo ""
    read -p "Type 'destroy-production' to confirm: " CONFIRM1
    
    if [ "$CONFIRM1" != "destroy-production" ]; then
        echo "Destruction cancelled"
        exit 0
    fi
fi

# Confirm destruction
read -p "Type 'yes' to confirm destruction of $ENVIRONMENT: " CONFIRM2

if [ "$CONFIRM2" != "yes" ]; then
    echo "Destruction cancelled"
    exit 0
fi

# Destroy infrastructure
echo ""
echo "Destroying infrastructure..."
terraform destroy -var-file="$VAR_FILE" -auto-approve

echo ""
echo "Infrastructure destroyed"
