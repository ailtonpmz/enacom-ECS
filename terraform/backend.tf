# backend.tf
# Configuração do backend remoto S3 para o Terraform.
# Esta configuração assume que o bucket S3 e a tabela DynamoDB já foram
# criados pelo projeto 'terraform-backend'.

terraform {
  backend "s3" {
    bucket         = "enacom-desafio-devops-1238xy721-tfstate"  # Nome do bucket criado pelo projeto de backend
    key            = "global/terraform.tfstate"                 # Caminho para o arquivo de estado no bucket
    region         = "us-east-1"                                # Região da AWS onde os recursos estão
    dynamodb_table = "terraform-1238xy721-lock"                 # Nome da tabela DynamoDB para o lock
    encrypt        = true                                       # Garante que o estado seja criptografado
  }
}
