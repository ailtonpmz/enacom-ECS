# variables.tf (Módulo IAM)

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
  default     = "Desafio_DevOps_Enacom"
}

variable "s3_input_bucket_arn" {
  description = "ARN do bucket S3 de entrada para conceder permissão de leitura."
  type        = string
}

variable "s3_output_bucket_arn" {
  description = "ARN do bucket S3 de saída para conceder permissão de escrita."
  type        = string
}
