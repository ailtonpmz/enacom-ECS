# outputs.tf (Bootstrap combinado)

output "s3_bucket_name" {
  description = "Nome do bucket S3 do estado."
  value       = aws_s3_bucket.terraform_state.bucket
}

output "dynamodb_table_name" {
  description = "Nome da tabela DynamoDB de lock."
  value       = aws_dynamodb_table.terraform_state_lock.name
}

output "github_actions_role_arn" {
  description = "ARN da IAM Role usada pelo GitHub Actions."
  value       = aws_iam_role.github_actions.arn
}
