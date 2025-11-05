# main.tf (Raiz)

# Este é o arquivo principal que orquestra a chamada de todos os módulos.

# --- Módulo S3 ---
# Cria os buckets S3 para a entrada (CSV) e saída (JSON) da aplicação.
module "s3_buckets" {
  source = "./modules/s3"

  input_bucket_name  = var.input_bucket_name
  output_bucket_name = var.output_bucket_name
  project_name       = var.project_name
}

# --- Módulo ECR ---
# Cria o repositório ECR para armazenar a imagem Docker da aplicação.
module "ecr_repository" {
  source = "./modules/ecr"

  ecr_repository_name = var.ecr_repository_name
  project_name        = var.project_name
}

# --- Módulo IAM ---
# Cria as roles e políticas IAM necessárias para a execução da tarefa ECS.
module "iam_roles" {
  source = "./modules/iam"

  project_name         = var.project_name
  s3_input_bucket_arn  = module.s3_buckets.input_bucket_arn
  s3_output_bucket_arn = module.s3_buckets.output_bucket_arn
}

# --- Módulo VPC ---
# Cria a rede dedicada para a aplicação, com sub-redes públicas e privadas.
module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  aws_region   = var.aws_region
  vpc_name     = var.vpc_name

  # Permite customizar blocos CIDR
  vpc_cidr_block             = var.vpc_cidr_block
  public_subnet_cidr_blocks  = var.public_subnet_cidr_blocks
  private_subnet_cidr_blocks = var.private_subnet_cidr_blocks
}

# --- Módulo ECS ---
# Provisiona o Cluster ECS, o Log Group e a Task Definition para a aplicação.
module "ecs_cluster" {
  source = "./modules/ecs"

  app_name                      = var.app_name
  ecs_cluster_name              = var.ecs_cluster_name
  aws_region                    = var.aws_region
  project_name                  = var.project_name
  ecr_repository_url            = module.ecr_repository.repository_url
  ecs_task_execution_role_arn   = module.iam_roles.ecs_task_execution_role_arn
  ecs_task_role_arn             = module.iam_roles.ecs_task_role_arn
  s3_input_bucket_name          = var.input_bucket_name
  s3_input_csv_key              = var.s3_input_csv_key
  s3_output_bucket_name         = var.output_bucket_name
  s3_output_json_key            = var.s3_output_json_key

  # Configurações de rede da VPC
  private_subnet_ids            = module.vpc.private_subnet_ids
  ecs_task_security_group_id    = module.vpc.ecs_task_security_group_id
}

# --- Módulo EventBridge ---
# Cria a automação que aciona a tarefa ECS quando um arquivo é carregado no S3.
module "eventbridge_trigger" {
  source = "./modules/eventbridge"

  project_name                  = var.project_name
  ecs_cluster_arn               = module.ecs_cluster.ecs_cluster_arn # Nota: Precisamos adicionar este output ao módulo ECS
  ecs_task_definition_arn       = module.ecs_cluster.ecs_task_definition_arn
  ecs_task_role_arn             = module.iam_roles.ecs_task_role_arn
  ecs_task_execution_role_arn   = module.iam_roles.ecs_task_execution_role_arn
  private_subnet_ids            = module.vpc.private_subnet_ids
  ecs_task_security_group_id    = module.vpc.ecs_task_security_group_id
  s3_input_bucket_name          = var.input_bucket_name
}
