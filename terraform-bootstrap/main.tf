# main.tf (Projeto único de Bootstrap)

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ==========================
# Backend Remoto (S3 + DynamoDB)
# ==========================

# Tabela DynamoDB para lock do estado
resource "aws_dynamodb_table" "terraform_state_lock" {
  name         = var.tfstate_dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name      = "DynamoDB Lock Table for Terraform"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Bucket S3 para o arquivo de estado
resource "aws_s3_bucket" "terraform_state" {
  bucket = var.tfstate_bucket_name

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name      = "S3 Bucket for Terraform State"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "versioning_tfstate" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption_tfstate" {
  bucket = aws_s3_bucket.terraform_state.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "public_access_tfstate" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ==========================
# IAM OIDC para GitHub Actions
# ==========================

resource "aws_iam_openid_connect_provider" "github" {
  url             = var.oidc_url
  client_id_list  = [var.oidc_audience]
  thumbprint_list = [var.oidc_thumbprint]

  tags = {
    ManagedBy = "Terraform"
    Project   = var.project_name
  }
}

resource "aws_iam_policy" "github_actions" {
  name        = var.iam_policy_name
  description = "Least-privilege policy for GitHub Actions pipeline to deploy infra"
  policy      = file(var.iam_policy_document_path)

  tags = {
    ManagedBy = "Terraform"
    Project   = var.project_name
  }
}

locals {
  trust_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = { Federated = aws_iam_openid_connect_provider.github.arn },
        Action    = "sts:AssumeRoleWithWebIdentity",
        Condition = {
          StringEquals = { "${var.oidc_host}:aud" = var.oidc_audience },
          StringLike   = { "${var.oidc_host}:sub" = "repo:${var.github_repo}:ref:refs/heads/${var.github_branch}" }
        }
      }
    ]
  })
}

resource "aws_iam_role" "github_actions" {
  name               = var.iam_role_name
  assume_role_policy = local.trust_policy

  tags = {
    ManagedBy = "Terraform"
    Project   = var.project_name
  }
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.github_actions.name
  policy_arn = aws_iam_policy.github_actions.arn
}
