# variables.tf (Módulo ECR)

variable "ecr_repository_name" {
  description = "Nome do repositório ECR para a aplicação."
  type        = string
}

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
  default     = "Desafio_DevOps_Enacom"
}
