# variables.tf (Módulo VPC)

variable "project_name" {
  description = "Nome do projeto para ser usado nas tags dos recursos."
  type        = string
}

variable "aws_region" {
  description = "Região da AWS onde os recursos estão localizados."
  type        = string
}

variable "vpc_cidr_block" {
  description = "Bloco CIDR para a VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr_blocks" {
  description = "Lista de blocos CIDR para as sub-redes públicas."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidr_blocks" {
  description = "Lista de blocos CIDR para as sub-redes privadas."
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "vpc_name" {
  description = "O nome a ser aplicado à tag 'Name' da VPC."
  type        = string
}
