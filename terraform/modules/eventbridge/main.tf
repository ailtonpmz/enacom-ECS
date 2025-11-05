# main.tf (Módulo EventBridge)

# --- IAM para EventBridge ---
# Esta role permite que o EventBridge inicie tarefas no nosso cluster ECS.
resource "aws_iam_role" "eventbridge_to_ecs" {
  name = "${var.project_name}-eventbridge-to-ecs-role"

  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "events.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name      = "${var.project_name}-eventbridge-to-ecs-role"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Política que concede as permissões necessárias para o EventBridge.
resource "aws_iam_policy" "eventbridge_to_ecs_policy" {
  name        = "${var.project_name}-eventbridge-to-ecs-policy"
  description = "Permite que o EventBridge execute a tarefa ECS Fargate"

  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = "ecs:RunTask",
        Resource = var.ecs_task_definition_arn, # Permissão apenas para a nossa task definition
        Condition = {
          StringEquals = { "ecs:cluster" = var.ecs_cluster_arn } # E apenas no nosso cluster
        }
      },
      {
        Effect   = "Allow",
        Action   = "iam:PassRole",
        # Permite que o EventBridge passe as roles para a tarefa, para que ela possa acessar S3, ECR, etc.
        Resource = [
          var.ecs_task_role_arn,
          var.ecs_task_execution_role_arn
        ]
      }
    ]
  })
}

# Anexa a política à role.
resource "aws_iam_role_policy_attachment" "eventbridge_to_ecs" {
  role       = aws_iam_role.eventbridge_to_ecs.name
  policy_arn = aws_iam_policy.eventbridge_to_ecs_policy.arn
}

# --- Regra do EventBridge ---
# Esta regra é o gatilho. Ela "escuta" por eventos de criação de objetos no S3.
resource "aws_cloudwatch_event_rule" "s3_upload_trigger" {
  name        = "${var.project_name}-s3-upload-trigger"
  description = "Aciona a tarefa ECS quando um arquivo CSV é carregado no bucket de entrada."

  # O padrão de evento filtra os eventos que nos interessam.
  event_pattern = jsonencode({
    source      = ["aws.s3"],
    "detail-type" = ["Object Created"],
    detail      = {
      bucket = {
        name = [var.s3_input_bucket_name]
      },
      object = {
        # Filtra para que a regra só seja acionada para arquivos .csv
        key = [{ "suffix" : ".csv" }]
      }
    }
  })
}

# --- Alvo do EventBridge ---
# Define o que acontece quando a regra é acionada: executar nossa tarefa ECS.
resource "aws_cloudwatch_event_target" "run_ecs_task" {
  rule      = aws_cloudwatch_event_rule.s3_upload_trigger.name
  target_id = "${var.project_name}-run-ecs-task"
  arn       = var.ecs_cluster_arn
  role_arn  = aws_iam_role.eventbridge_to_ecs.arn

  # Especifica qual tarefa executar e como executá-la.
  ecs_target {
    task_count          = 1
    task_definition_arn = var.ecs_task_definition_arn
    launch_type         = "FARGATE"
    
    # Configuração de rede essencial para que a tarefa seja executada na nossa VPC privada.
    network_configuration {
      subnets         = var.private_subnet_ids
      security_groups = [var.ecs_task_security_group_id]
      assign_public_ip = false
    }
  }
}
