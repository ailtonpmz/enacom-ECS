# terraform-bootstrap/terraform.tfvars

# Identidade e região
project_name = "Desafio_DevOps_Enacom"
aws_region   = "us-east-1"

# Backend remoto (deve casar com terraform/backend.tf)
tfstate_bucket_name          = "enacom-desafio-devops-1238xy721-tfstate"
tfstate_dynamodb_table_name  = "terraform-1238xy721-lock"

# Repositório e branch autorizados
github_repo      = "ailtonpmz/enacom-ECS"
github_branch    = "main"

# Nomes de IAM
iam_role_name             = "github_actions_role"
iam_policy_name           = "github_actions_policy"
iam_policy_document_path  = "../scripts/github_actions_iam_policy.json"

# OIDC GitHub
oidc_url       = "https://token.actions.githubusercontent.com"
oidc_host      = "token.actions.githubusercontent.com"
oidc_audience  = "sts.amazonaws.com"
oidc_thumbprint = "6938fd4d98bab03faadb97b34396831e3780aea1"
