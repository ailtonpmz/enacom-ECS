# main.tf (Módulo VPC)

# Cria a Virtual Private Cloud (VPC)
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = var.vpc_name
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Cria o Internet Gateway para permitir comunicação entre a VPC e a internet
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project_name}-igw"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Cria sub-redes públicas em duas Zonas de Disponibilidade (AZs) para alta disponibilidade
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidr_blocks)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr_blocks[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true # Instâncias aqui receberão IP público

  tags = {
    Name        = "${var.project_name}-public-subnet-${count.index + 1}"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Cria sub-redes privadas em duas Zonas de Disponibilidade (AZs)
resource "aws_subnet" "private" {
  count                   = length(var.private_subnet_cidr_blocks)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr_blocks[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false # Instâncias aqui NÃO receberão IP público

  tags = {
    Name        = "${var.project_name}-private-subnet-${count.index + 1}"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Aloca IPs Elásticos para os NAT Gateways
resource "aws_eip" "nat" {
  count      = length(var.public_subnet_cidr_blocks)
  domain     = "vpc"
  depends_on = [aws_internet_gateway.main]

  tags = {
    Name      = "${var.project_name}-nat-eip-${count.index + 1}"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Cria os NAT Gateways, um em cada sub-rede pública
resource "aws_nat_gateway" "main" {
  count         = length(var.public_subnet_cidr_blocks)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  depends_on    = [aws_internet_gateway.main]

  tags = {
    Name        = "${var.project_name}-nat-gw-${count.index + 1}"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Cria a tabela de rotas para as sub-redes públicas
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  # Rota para o tráfego de saída via Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "${var.project_name}-public-rt"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Associa a tabela de rotas pública às sub-redes públicas
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidr_blocks)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Cria tabelas de rotas para as sub-redes privadas (uma por AZ)
resource "aws_route_table" "private" {
  count  = length(var.private_subnet_cidr_blocks)
  vpc_id = aws_vpc.main.id

  # Rota para o tráfego de saída via NAT Gateway correspondente
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = {
    Name        = "${var.project_name}-private-rt-${count.index + 1}"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Associa as tabelas de rotas privadas às sub-redes privadas
resource "aws_route_table_association" "private" {
  count          = length(var.private_subnet_cidr_blocks)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# --- VPC Endpoints ---
# Endpoint do S3 para permitir acesso ao S3 a partir da subnet privada
resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.main.id
  service_name = "com.amazonaws.${var.aws_region}.s3"
  route_table_ids = [for r in aws_route_table.private : r.id]

  tags = {
    Name      = "${var.project_name}-s3-vpc-endpoint"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Endpoint do ECR para puxar imagens
resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [for s in aws_subnet.private : s.id]
  security_group_ids  = [aws_security_group.vpc_endpoint.id]

  tags = {
    Name      = "${var.project_name}-ecr-api-endpoint"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [for s in aws_subnet.private : s.id]
  security_group_ids  = [aws_security_group.vpc_endpoint.id]

  tags = {
    Name      = "${var.project_name}-ecr-dkr-endpoint"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Endpoint do CloudWatch para enviar logs
resource "aws_vpc_endpoint" "logs" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [for s in aws_subnet.private : s.id]
  security_group_ids  = [aws_security_group.vpc_endpoint.id]

  tags = {
    Name      = "${var.project_name}-logs-endpoint"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}


# --- Security Groups ---

# Security Group para os VPC Endpoints
resource "aws_security_group" "vpc_endpoint" {
  name        = "${var.project_name}-vpc-endpoint-sg"
  description = "Allows HTTPS traffic to the VPC Endpoints"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name      = "${var.project_name}-vpc-endpoint-sg"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# Security Group para a tarefa ECS
resource "aws_security_group" "ecs_task" {
  name        = "${var.project_name}-ecs-task-sg"
  description = "Allows only egress traffic for the ECS task"
  vpc_id      = aws_vpc.main.id

  # Nenhuma regra de entrada (ingress) é necessária, pois a tarefa não recebe conexões
  
  # Regra de saída (egress) para permitir que a tarefa acesse a internet (via NAT) e os endpoints
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Permite todo o tráfego
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-ecs-task-sg"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Data source para obter as zonas de disponibilidade disponíveis na região
data "aws_availability_zones" "available" {
  state = "available"
}
