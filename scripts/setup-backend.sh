#!/usr/bin/env bash
set -euo pipefail

# Setup S3 backend and DynamoDB lock table for Terraform state.
# Idempotent — safe to run multiple times.
#
# Requires: AWS CLI configured with appropriate credentials.
# Usage: ./scripts/setup-backend.sh [region] [bucket-name] [table-name]

REGION="${1:-us-east-1}"
BUCKET="${2:-tf-starter-state}"
TABLE="${3:-tf-starter-locks}"

echo "==> Setting up Terraform backend in ${REGION}"
echo "    S3 bucket: ${BUCKET}"
echo "    DynamoDB table: ${TABLE}"

# Create S3 bucket for state
if aws s3api head-bucket --bucket "${BUCKET}" 2>/dev/null; then
  echo "==> S3 bucket '${BUCKET}' already exists"
else
  echo "==> Creating S3 bucket '${BUCKET}'..."
  if [ "${REGION}" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}"
  else
    aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}" \
      --create-bucket-configuration LocationConstraint="${REGION}"
  fi
fi

# Enable versioning
echo "==> Enabling versioning on '${BUCKET}'..."
aws s3api put-bucket-versioning --bucket "${BUCKET}" \
  --versioning-configuration Status=Enabled

# Enable encryption
echo "==> Enabling encryption on '${BUCKET}'..."
aws s3api put-bucket-encryption --bucket "${BUCKET}" \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
  }'

# Block public access
echo "==> Blocking public access on '${BUCKET}'..."
aws s3api put-public-access-block --bucket "${BUCKET}" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# Create DynamoDB table for state locking
if aws dynamodb describe-table --table-name "${TABLE}" --region "${REGION}" >/dev/null 2>&1; then
  echo "==> DynamoDB table '${TABLE}' already exists"
else
  echo "==> Creating DynamoDB table '${TABLE}'..."
  aws dynamodb create-table \
    --table-name "${TABLE}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${REGION}"
fi

echo "==> Backend setup complete!"
echo ""
echo "Add this to your backend.tf:"
echo ""
echo "  terraform {"
echo "    backend \"s3\" {"
echo "      bucket         = \"${BUCKET}\""
echo "      key            = \"<env>/terraform.tfstate\""
echo "      region         = \"${REGION}\""
echo "      dynamodb_table = \"${TABLE}\""
echo "      encrypt        = true"
echo "    }"
echo "  }"
