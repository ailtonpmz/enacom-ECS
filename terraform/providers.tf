# providers.tf

# Define a versão mínima do Terraform necessária para executar este código.
# Isso garante que o ambiente tenha os recursos esperados.
terraform {
  required_version = ">= 1.0"

  # Define os providers necessários e suas versões.
  # Fixar as versões é uma boa prática para garantir a estabilidade da infraestrutura.
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Configura o provider da AWS.
# A região pode ser definida aqui ou através de variáveis de ambiente.
provider "aws" {
  region = var.aws_region
}
