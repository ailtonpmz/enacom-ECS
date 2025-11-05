# main.tf (Módulo IAM)

# --- IAM Role para a Execução da Tarefa ECS ---
# Esta role será assumida pela tarefa Fargate para permitir que ela interaja com outros serviços AWS.
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs-task-execution-role"

  # A política de confiança define quais entidades podem assumir esta role.
  # Neste caso, permitimos que o serviço ECS (tasks.ecs.amazonaws.com) a assuma.
  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "IAM Role for ECS Task Execution"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Anexa a política gerenciada pela AWS 'AmazonECSTaskExecutionRolePolicy'.
# Esta política concede as permissões básicas que a tarefa ECS precisa para
# iniciar, como puxar imagens do ECR e enviar logs para o CloudWatch.
resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy_attachment" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# --- IAM Role para a Tarefa ECS ---
# Esta role concede à aplicação dentro do contêiner as permissões para acessar outros recursos AWS.
resource "aws_iam_role" "ecs_task_role" {
  name = "ecs-task-role"

  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "IAM Role for the application running in ECS Task"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# --- Política IAM para Acesso aos Buckets S3 ---
# Define permissões específicas para a aplicação acessar os buckets S3 de entrada e saída.
resource "aws_iam_policy" "s3_access_policy" {
  name        = "s3-access-policy-for-ecs-task"
  description = "Permite que a tarefa ECS leia do bucket de entrada e escreva no bucket de saída."

  # A política é definida em um documento JSON, seguindo o princípio de privilégio mínimo.
  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "s3:GetObject"
        ],
        Resource = "${var.s3_input_bucket_arn}/*" # Permissão de leitura para todos os objetos no bucket de entrada
      },
      {
        Effect   = "Allow",
        Action   = [
          "s3:PutObject"
        ],
        Resource = "${var.s3_output_bucket_arn}/*" # Permissão de escrita para todos os objetos no bucket de saída
      }
    ]
  })
}

# Anexa a política de acesso ao S3 à role da tarefa ECS.
resource "aws_iam_role_policy_attachment" "s3_access_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# --- IAM Role para o EventBridge acionar a Tarefa ECS ---
# Esta role permite que o EventBridge inicie a tarefa Fargate.
resource "aws_iam_role" "eventbridge_ecs_role" {
  name = "eventbridge-ecs-role"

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
    Name        = "IAM Role for EventBridge to trigger ECS Task"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
