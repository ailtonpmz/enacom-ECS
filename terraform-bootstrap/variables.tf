# variables.tf (Bootstrap combinado)

variable "project_name" {
  description = "Nome do projeto para tagging."
  type        = string
  default     = "Desafio_DevOps_Enacom"
}

variable "aws_region" {
  description = "Região da AWS para provisionamento."
  type        = string
  default     = "us-east-1"
}

# Backend remoto
variable "tfstate_bucket_name" {
  description = "Nome do bucket S3 para o estado do Terraform (deve casar com terraform/backend.tf)."
  type        = string
  default     = "enacom-desafio-devops-tfstate"
}

variable "tfstate_dynamodb_table_name" {
  description = "Nome da tabela DynamoDB para lock do Terraform (deve casar com terraform/backend.tf)."
  type        = string
  default     = "terraform-lock"
}

# GitHub OIDC / IAM
variable "github_repo" {
  description = "Repositório GitHub autorizado (owner/repo)."
  type        = string
}

variable "github_branch" {
  description = "Branch autorizada."
  type        = string
  default     = "main"
}

variable "iam_role_name" {
  description = "Nome da IAM Role usada pelo GitHub Actions."
  type        = string
  default     = "github_actions_role"
}

variable "iam_policy_name" {
  description = "Nome da IAM Policy (least privilege)."
  type        = string
  default     = "github_actions_policy"
}

variable "iam_policy_document_path" {
  description = "Caminho para o JSON da IAM Policy."
  type        = string
  default     = "../scripts/github_actions_iam_policy.json"
}

variable "oidc_url" {
  description = "URL do provedor OIDC do GitHub."
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

variable "oidc_host" {
  description = "Host OIDC (usado nas condições da trust policy)."
  type        = string
  default     = "token.actions.githubusercontent.com"
}

variable "oidc_audience" {
  description = "Audience aceito pelo OIDC (sts.amazonaws.com)."
  type        = string
  default     = "sts.amazonaws.com"
}

variable "oidc_thumbprint" {
  description = "Thumbprint público do OIDC do GitHub."
  type        = string
  default     = "6938fd4d98bab03faadb97b34396831e3780aea1"
}
