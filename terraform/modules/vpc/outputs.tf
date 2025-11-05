# outputs.tf (Módulo VPC)

output "vpc_id" {
  description = "O ID da VPC criada."
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Lista dos IDs das sub-redes privadas."
  value       = [for subnet in aws_subnet.private : subnet.id]
}

output "public_subnet_ids" {
  description = "Lista dos IDs das sub-redes públicas."
  value       = [for subnet in aws_subnet.public : subnet.id]
}

output "ecs_task_security_group_id" {
  description = "O ID do Security Group para a tarefa ECS."
  value       = aws_security_group.ecs_task.id
}
