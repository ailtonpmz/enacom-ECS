# outputs.tf (Módulo IAM)

output "ecs_task_execution_role_arn" {
  description = "O ARN da IAM role de execução da tarefa ECS."
  value       = aws_iam_role.ecs_task_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "O ARN da IAM role da tarefa ECS (para a aplicação)."
  value       = aws_iam_role.ecs_task_role.arn
}

output "eventbridge_ecs_role_arn" {
  description = "O ARN da IAM role para o EventBridge acionar a tarefa ECS."
  value       = aws_iam_role.eventbridge_ecs_role.arn
}
