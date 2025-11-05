# outputs.tf (Raiz)

output "ecr_repository_url" {
  description = "A URL do repositório ECR da aplicação."
  value       = module.ecr_repository.repository_url
}
