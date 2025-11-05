# variables.tf

variable "aws_region" {
  description = "A região da AWS onde os recursos serão criados."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
  default     = "Desafio_DevOps_Enacom"
}

variable "app_name" {
  description = "Nome da aplicação, usado para nomear recursos do ECS."
  type        = string
  default     = "fipe-processor-app"
}

variable "input_bucket_name" {
  description = "Nome do bucket S3 para armazenar o arquivo CSV de entrada."
  type        = string
  default     = "enacom-desafio-devops-input-csv"
}

variable "output_bucket_name" {
  description = "Nome do bucket S3 para armazenar o arquivo JSON de saída."
  type        = string
  default     = "enacom-desafio-devops-output-json"
}

variable "s3_input_csv_key" {
  description = "Caminho (chave) do arquivo CSV no bucket de entrada."
  type        = string
  default     = "tabela-fipe-historico-precos.csv"
}

variable "s3_output_json_key" {
  description = "Caminho (chave) para o arquivo JSON no bucket de saída."
  type        = string
  default     = "preco_medio_por_ano_marca.json"
}

variable "ecr_repository_name" {
  description = "Nome do repositório ECR para a aplicação."
  type        = string
  default     = "enacom/desafio-devops-app"
}

variable "ecs_cluster_name" {
  description = "Nome do Cluster ECS."
  type        = string
  default     = "fipe-processor-cluster"
}

variable "vpc_name" {
  description = "Nome customizado para a VPC."
  type        = string
  default     = "enacom-desafio-vpc"
}

# --- Networking ---
# Permite customizar os blocos CIDR da VPC e de suas sub-redes.
variable "vpc_cidr_block" {
  description = "Bloco CIDR para a VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr_blocks" {
  description = "Lista de blocos CIDR para as sub-redes públicas."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidr_blocks" {
  description = "Lista de blocos CIDR para as sub-redes privadas."
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}