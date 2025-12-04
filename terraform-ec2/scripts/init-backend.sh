#!/bin/bash
# Script to initialize Terraform backend S3 bucket

set -e

BUCKET_NAME="winno8-terraform-state"
REGION="eu-west-1"

echo "Initializing Terraform backend..."
echo "Bucket: $BUCKET_NAME"
echo "Region: $REGION"
echo ""

if aws s3 ls "s3://$BUCKET_NAME" 2>&1 | grep -q 'NoSuchBucket'; then
    echo "Creating S3 bucket for Terraform state..."


    aws s3api create-bucket \
        --bucket "$BUCKET_NAME" \
        --region "$REGION" \
        --create-bucket-configuration LocationConstraint="$REGION"
    
    echo "Bucket created"
    
    echo "Enabling versioning..."
    aws s3api put-bucket-versioning \
        --bucket "$BUCKET_NAME" \
        --versioning-configuration Status=Enabled
    
    echo "Versioning enabled"
    
    echo "Enabling encryption..."
    aws s3api put-bucket-encryption \
        --bucket "$BUCKET_NAME" \
        --server-side-encryption-configuration '{
            "Rules": [{
                "ApplyServerSideEncryptionByDefault": {
                    "SSEAlgorithm": "AES256"
                },
                "BucketKeyEnabled": true
            }]
        }'
    
    echo "Encryption enabled"
    
    echo "Blocking public access..."
    aws s3api put-public-access-block \
        --bucket "$BUCKET_NAME" \
        --public-access-block-configuration \
            "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
    
    echo "Public access blocked"
    
    echo ""
    echo "Backend bucket initialized successfully!"
else
    echo "Bucket already exists"
fi

echo ""
echo "Initializing Terraform..."
terraform init

echo ""
echo "Terraform backend initialization complete!"
