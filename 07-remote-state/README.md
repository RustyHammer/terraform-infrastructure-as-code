# 07 — Remote State

By default, Terraform stores state locally in `terraform.tfstate`. For teams, this breaks down — remote state solves it.

## The Problem with Local State

| Issue | Impact |
|-------|--------|
| **No sharing** | Teammates can't see or use each other's state |
| **No locking** | Two people running `apply` simultaneously = corruption |
| **No versioning** | Accidentally delete tfstate = lose everything |
| **No encryption** | State contains sensitive data (passwords, IPs) in plain text |

## S3 Backend Solution

Store state in S3 with DynamoDB for locking:

```
terraform apply
    → State written to S3 bucket
    → Lock acquired via DynamoDB
    → Other users blocked until lock released
```

## Setup

### 1. Create S3 Bucket + DynamoDB Table

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket my-terraform-state-bucket \
  --region eu-west-1 \
  --create-bucket-configuration LocationConstraint=eu-west-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket my-terraform-state-bucket \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
  }'

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

### 2. Configure Backend

Copy `backend.tf.example` to `backend.tf` and add it to your Terraform config:

```bash
cp backend.tf.example backend.tf
# Edit with your bucket name
terraform init  # Migrates local state to S3
```

## Files

| File | Purpose |
|------|---------|
| `backend.tf.example` | S3 backend configuration template |

## Important Notes

- The S3 bucket and DynamoDB table must be created **before** configuring the backend
- `terraform init` with a new backend will offer to migrate existing state
- State versioning in S3 allows recovery from accidental state corruption
- The DynamoDB lock prevents concurrent `terraform apply` operations
