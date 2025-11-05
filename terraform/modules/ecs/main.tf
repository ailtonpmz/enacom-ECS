# main.tf (Módulo ECS)

# Cria um Cluster ECS. Um cluster é um agrupamento lógico de tarefas ou serviços.
resource "aws_ecs_cluster" "main_cluster" {
  name = var.ecs_cluster_name

  tags = {
    Name        = "Cluster ECS para a aplicação FIPE"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Cria um Log Group no CloudWatch para armazenar os logs da nossa aplicação.
resource "aws_cloudwatch_log_group" "app_log_group" {
  name              = "/ecs/${var.app_name}"
  retention_in_days = 30 # Define por quanto tempo os logs serão retidos

  tags = {
    Name        = "Log Group para a aplicação FIPE"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Define a Tarefa (Task Definition) do ECS.
# A Task Definition é que descreve como a aplicação deve ser executada.
resource "aws_ecs_task_definition" "app_task" {
  family                   = "${var.app_name}-task"
  network_mode             = "awsvpc" # Modo de rede necessário para o Fargate
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = var.ecs_task_execution_role_arn # Role para puxar imagem e enviar logs
  task_role_arn            = var.ecs_task_role_arn           # Role para a aplicação acessar S3

  # A definição do contêiner especifica a imagem, logs, variáveis de ambiente, etc.
  container_definitions = jsonencode([
    {
      name      = var.app_name,
      image     = "${var.ecr_repository_url}:latest", # URL do repositório ECR com tag latest
      essential = true,
      
      # Configuração de logging
      logConfiguration = {
        logDriver = "awslogs",
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app_log_group.name,
          "awslogs-region"        = var.aws_region,
          "awslogs-stream-prefix" = "ecs"
        }
      },

      # Variáveis de ambiente que serão passadas para a aplicação Python
      environment = [
        {
          name  = "S3_BUCKET_INPUT",
          value = var.s3_input_bucket_name
        },
        {
          name  = "S3_KEY_INPUT_CSV",
          value = var.s3_input_csv_key
        },
        {
          name  = "S3_BUCKET_OUTPUT",
          value = var.s3_output_bucket_name
        },
        {
          name  = "S3_KEY_OUTPUT_JSON",
          value = var.s3_output_json_key
        }
      ]
    }
  ])

  tags = {
    Name        = "Task Definition para a aplicação FIPE"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
