# outputs.tf (Módulo ECS)

output "ecs_cluster_name" {
  description = "O nome do Cluster ECS criado."
  value       = aws_ecs_cluster.main_cluster.name
}

output "ecs_cluster_arn" {
  description = "O ARN do Cluster ECS criado."
  value       = aws_ecs_cluster.main_cluster.arn
}

output "cloudwatch_log_group_name" {
  description = "O nome do Log Group do CloudWatch criado para a aplicação."
  value       = aws_cloudwatch_log_group.app_log_group.name
}

output "ecs_task_definition_arn" {
  description = "O ARN da Task Definition do ECS."
  value       = aws_ecs_task_definition.app_task.arn
}
