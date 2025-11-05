# main.tf (Módulo ECR)

# Cria um repositório no AWS Elastic Container Registry (ECR)
resource "aws_ecr_repository" "app_repository" {
  name                 = var.ecr_repository_name
  image_tag_mutability = "MUTABLE" # Permite que as tags de imagem sejam sobrescritas
  force_delete         = true       # Permite destruir o repositório mesmo com imagens

  # Configuração de escaneamento de imagens para vulnerabilidades
  # O escaneamento é iniciado sempre que uma nova imagem é enviada (push)
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "ECR Repository for FIPE processing application"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Define uma política de ciclo de vida para o repositório ECR
# Esta política ajuda a gerenciar o número de imagens armazenadas, evitando custos desnecessários
resource "aws_ecr_lifecycle_policy" "app_repository_policy" {
  repository = aws_ecr_repository.app_repository.name

  # A política é definida em um documento JSON
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Manter apenas as últimas 10 imagens",
        selection = {
          tagStatus   = "any", # Aplica-se a imagens com e sem tag
          countType   = "imageCountMoreThan",
          countNumber = 10
        },
        action = {
          type = "expire"
        }
      }
    ]
  })
}
