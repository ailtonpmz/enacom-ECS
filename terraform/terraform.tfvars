# Este é o arquivo central de configuração para a infraestrutura Terraform.
# Edite os valores abaixo para customizar os nomes e configurações do seu deploy.

aws_region           = "us-east-1"
project_name         = "Desafio_DevOps_Enacom"
app_name             = "fipe-processor-app"
input_bucket_name    = "enacom-desafio-devops-1238xy721-input-csv"
output_bucket_name   = "enacom-desafio-devops-1238xy721-output-json"
s3_input_csv_key     = "tabela-fipe-historico-precos.csv"
s3_output_json_key   = "preco_medio_por_ano_marca.json"
ecr_repository_name  = "enacom/desafio-devops-app"
ecs_cluster_name     = "fipe-processor-cluster"
vpc_name             = "enacom-desafio-vpc"

# --- Networking ---
# Personalize os blocos CIDR da VPC e sub-redes, se desejar
vpc_cidr_block             = "10.0.0.0/16"
public_subnet_cidr_blocks  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidr_blocks = ["10.0.101.0/24", "10.0.102.0/24"]