# outputs.tf (Módulo S3)

output "input_bucket_id" {
  description = "O ID do bucket S3 de entrada."
  value       = aws_s3_bucket.input_bucket.id
}

output "input_bucket_arn" {
  description = "O ARN do bucket S3 de entrada."
  value       = aws_s3_bucket.input_bucket.arn
}

output "output_bucket_id" {
  description = "O ID do bucket S3 de saída."
  value       = aws_s3_bucket.output_bucket.id
}

output "output_bucket_arn" {
  description = "O ARN do bucket S3 de saída."
  value       = aws_s3_bucket.output_bucket.arn
}
