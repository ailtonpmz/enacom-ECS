# main.tf (Módulo S3)

# --- Bucket S3 para os Dados de Entrada (Input) ---

resource "aws_s3_bucket" "input_bucket" {
  bucket        = var.input_bucket_name
  force_destroy = true

  tags = {
    Name        = "Bucket para CSV de entrada da aplicação FIPE"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "input_bucket_versioning" {
  bucket = aws_s3_bucket.input_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "input_bucket_encryption" {
  bucket = aws_s3_bucket.input_bucket.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "input_bucket_public_access" {
  bucket = aws_s3_bucket.input_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Habilita integração com EventBridge para o bucket de entrada
resource "aws_s3_bucket_notification" "input_bucket_events" {
  bucket      = aws_s3_bucket.input_bucket.id
  eventbridge = true
}

# --- Bucket S3 para os Dados de Saída (Output) ---

resource "aws_s3_bucket" "output_bucket" {
  bucket        = var.output_bucket_name
  force_destroy = true

  tags = {
    Name        = "Bucket para JSON de saída da aplicação FIPE"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "output_bucket_versioning" {
  bucket = aws_s3_bucket.output_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "output_bucket_encryption" {
  bucket = aws_s3_bucket.output_bucket.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "output_bucket_public_access" {
  bucket = aws_s3_bucket.output_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Adiciona uma política de ciclo de vida ao bucket de saída para expirar objetos antigos.
resource "aws_s3_bucket_lifecycle_configuration" "output_bucket_lifecycle" {
  bucket = aws_s3_bucket.output_bucket.id

  rule {
    id     = "expire-old-json-files"
    status = "Enabled"

    # Exclui objetos após 30 dias.
    expiration {
      days = 30
    }

    # Filtro para aplicar esta regra apenas a arquivos .json
    filter {
      prefix = "" # Aplica a todos os objetos, mas podemos restringir se necessário
    }
  }
}
