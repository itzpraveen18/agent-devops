# Terraform backend configuration (S3 + DynamoDB)
#
# INITIAL SETUP INSTRUCTIONS:
# 1. Run `terraform init` WITHOUT this backend configured (state stored locally)
# 2. Run `terraform apply` to create the resources below
# 3. Once the S3 bucket and DynamoDB table exist, uncomment the terraform block below
# 4. Run `terraform init -migrate-state` to migrate state from local to S3
#
# Uncomment the backend block below once the backend resources are created:
# STEP 1: Keep local state while creating backend resources
# STEP 2: Uncomment terraform block below
# STEP 3: Run terraform init -migrate-state
# STEP 4: Remove resource definitions below once backend is created

# terraform {
#   backend "s3" {
#     bucket         = "praveen-frontend-terraform-state"
#     key            = "production/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-locks"
#     encrypt        = true
#   }
# }

# Resource: S3 bucket for Terraform state
resource "aws_s3_bucket" "terraform_state" {
  bucket = "praveen-frontend-terraform-state"

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB table for Terraform state locking
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}
