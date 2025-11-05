# variables.tf (Módulo ECS)

variable "app_name" {
  description = "Nome da aplicação, usado para nomear recursos."
  type        = string
}

variable "ecs_cluster_name" {
  description = "Nome do Cluster ECS."
  type        = string
}

variable "task_cpu" {
  description = "Quantidade de CPU (em unidades) a ser alocada para a tarefa."
  type        = number
  default     = 1024 # 1 vCPU
}

variable "task_memory" {
  description = "Quantidade de memória (em MiB) a ser alocada para a tarefa."
  type        = number
  default     = 2048 # 2 GB
}

variable "aws_region" {
  description = "Região da AWS onde os recursos estão localizados."
  type        = string
}

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
}

variable "ecr_repository_url" {
  description = "URL do repositório ECR onde a imagem da aplicação está armazenada."
  type        = string
}

variable "ecs_task_execution_role_arn" {
  description = "ARN da IAM Role de execução da tarefa ECS."
  type        = string
}

variable "ecs_task_role_arn" {
  description = "ARN da IAM Role da tarefa ECS (para a aplicação)."
  type        = string
}

variable "s3_input_bucket_name" {
  description = "Nome do bucket S3 de entrada."
  type        = string
}

variable "s3_input_csv_key" {
  description = "Caminho (chave) do arquivo CSV no bucket de entrada."
  type        = string
}

variable "s3_output_bucket_name" {
  description = "Nome do bucket S3 de saída."
  type        = string
}

variable "s3_output_json_key" {
  description = "Caminho (chave) para o arquivo JSON no bucket de saída."
  type        = string
}

variable "private_subnet_ids" {
  description = "Lista dos IDs das sub-redes privadas onde a tarefa será executada."
  type        = list(string)
}

variable "ecs_task_security_group_id" {
  description = "O ID do Security Group a ser associado à tarefa ECS."
  type        = string
}
