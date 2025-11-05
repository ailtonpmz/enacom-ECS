# variables.tf (Módulo S3)

variable "input_bucket_name" {
  description = "Nome do bucket S3 para armazenar o arquivo CSV de entrada."
  type        = string
}

variable "output_bucket_name" {
  description = "Nome do bucket S3 para armazenar o arquivo JSON de saída."
  type        = string
}

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
  default     = "Desafio_DevOps_Enacom"
}
