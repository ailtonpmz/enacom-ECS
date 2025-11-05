# outputs.tf (Módulo ECR)

output "repository_url" {
  description = "A URL do repositório ECR."
  value       = aws_ecr_repository.app_repository.repository_url
}

output "repository_name" {
  description = "O nome do repositório ECR."
  value       = aws_ecr_repository.app_repository.name
}
