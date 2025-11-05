# variables.tf (Módulo EventBridge)

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
}

variable "ecs_cluster_arn" {
  description = "ARN do cluster ECS onde a tarefa será executada."
  type        = string
}

variable "ecs_task_definition_arn" {
  description = "ARN da task definition a ser executada."
  type        = string
}

variable "ecs_task_role_arn" {
  description = "ARN da IAM role da tarefa (para a política de PassRole)."
  type        = string
}

variable "ecs_task_execution_role_arn" {
  description = "ARN da IAM role de execução da tarefa (para a política de PassRole)."
  type        = string
}

variable "private_subnet_ids" {
  description = "Lista de IDs das sub-redes privadas para a tarefa."
  type        = list(string)
}

variable "ecs_task_security_group_id" {
  description = "ID do security group para a tarefa."
  type        = string
}

variable "s3_input_bucket_name" {
  description = "Nome do bucket S3 de entrada que acionará o evento."
  type        = string
}
