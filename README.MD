# FIPE Processor — GitHub Actions + Terraform + AWS

## TL;DR
- Processa um CSV FIPE no S3 com pandas e grava um JSON no S3.
- Infra 100% como código (Terraform) e CI/CD no GitHub Actions.
- Workflows: `bootstrap` (1x), `deploy` (contínuo), `destroy` (manual).

## Como usar (FORK recomendado) — 3 passos
1) Ajuste os tfvars do seu fork
   - `terraform-bootstrap/terraform.tfvars`:
     - `github_repo`: (ajuste para seu repositório (owner/repo))
     - `github_branch`: (branch alvo (ex.: `main`))
     - `tfstate_bucket_name`: (Ajuste para nome único do bucket S3 do tfstate)
     - `tfstate_dynamodb_table_name`: (Ajuste para nome único da tabela DynamoDB)
     - `iam_role_name`
     - `iam_policy_name`
     
   - `terraform/terraform.tfvars`:
     - `aws_region`
     - `project_name`
     - `app_name`
     - `input_bucket_name` : (Ajuste para nome único do bucket S3 )
     - `output_bucket_name`: (Ajuste para nome único do bucket S3 )
     - `s3_input_csv_key`
     - `s3_output_json_key`
     - `ecr_repository_name`
     - `ecs_cluster_name`
     - `vpc_*`
   - `terraform/backend.tf`:
     - `bucket`: ( igual ao `tfstate_bucket_name` dos tfvars do bootstrap)
     - `key` 
     - `region`: ( mesma região configurada nos tfvars )
     - `dynamodb_table`: ( igual ao `tfstate_dynamodb_table_name` dos tfvars do bootstrap)

2) Crie os Secrets (Settings → Secrets and variables → Actions → New repository secret)
   - `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` (usados só no bootstrap).

3) Rode os workflows em GitHub Actions
   - Importante: primeira execução é manual. Ordem recomendada: 1) Bootstrap → 2) Deploy. Use "Destroy" apenas quando quiser remover tudo.
   - `Bootstrap Terraform (Backend + IAM para OIDC)`: executa 1x; salva o ARN como artifact e tenta definir `AWS_ROLE_ARN`.
   - `Deploy do Processador FIPE para AWS`: aplica infra apenas se houver mudança; constrói/pusha imagem só quando necessário; faz upload do CSV se mudou (dispara o ECS via EventBridge).
   - `Destruir Infraestrutura`: manual; limpa app e bootstrap em ordem segura.

Observações
- Se não puder fazer fork, crie um repositório novo a partir deste código e siga os mesmos passos.
- Atualize `github_repo`/`github_branch` nos tfvars do bootstrap para refletir seu fork; caso contrário, o OIDC não assumirá a Role.

## Workflows (arquivos em `.github/workflows/`)
- `bootstrap.yml`
  - Cria S3 (tfstate), DynamoDB (lock), OIDC Provider e Role/Policy para o GitHub Actions.
  - Dispara em push quando o próprio bootstrap muda ou manualmente; só roda se `AWS_ROLE_ARN` estiver vazio.
  - Importa recursos existentes antes do apply (idempotente).

- `deploy.yml`
  - Resolve ARN (artifact → input → repo var), assume a Role por OIDC.
  - `terraform plan -detailed-exitcode`; `apply` apenas se houver diferenças.
  - Build/push de imagem só quando arquivos do app mudam ou se faltar `latest` no ECR.
  - Se o CSV mudou (ou não existe no S3), faz upload e o EventBridge dispara o ECS.

- `destroy.yml`
  - Manual (confirmação `DESTROY`).
  - Ordem: App (esvazia buckets + `destroy`) → Bootstrap (IAM/OIDC/DynamoDB com `-target`) → apaga S3 do tfstate por CLI.

## Arquitetura (por que essas escolhas)
- OIDC (GitHub Actions → AWS)
  - Sem chaves estáticas, escopo por repo/branch, credenciais efêmeras e auditáveis.
- S3 (tfstate) + DynamoDB (lock)
  - Estado remoto versionado e lock contra concorrência; pronto para CI.
- EventBridge (gatilho do processamento)
  - Sem cron/polling: reage ao upload do CSV no S3 e dispara o ECS.
  - Reprocessamento simples: reenviar arquivo ou criar nova regra.
  - Menos permissão no app: orquestração fica nas regras do serviço.
- Rede privada (VPC e sub-redes privadas)
  - Tasks ECS sem IP público (menor superfície de ataque e compliance).
  - Tráfego a serviços AWS preferencialmente por VPCE (privado).
- NAT Gateway (saída controlada)
  - Permite saída à internet quando preciso (ex.: instalar libs, consultas públicas).
- VPC Endpoints (acesso privado a serviços AWS)
  - S3 (Gateway): tráfego ao S3 sem internet, menor custo de NAT.
  - ECR API/DKR e CloudWatch Logs (Interface): pull/push e logs sem sair da VPC.
- ECS Fargate (em vez de Lambda)
  - pandas/numpy em Docker; sem limite de 15 min; CPU/Mem sob medida, logs por tarefa.
## Observabilidade
- Logs: CloudWatch (task ECS) com grupo dedicado e retenção configurável.

