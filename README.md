# AWS Enterprise Platform (Fase 2)

Plataforma web de **Service Desk / gestão de chamados** demonstrando uma stack completa e moderna em nuvem AWS: API .NET 8, frontend React 19 + Vite, PostgreSQL, containerização Docker, infraestrutura declarativa com Terraform e CI/CD com GitHub Actions.

Projeto de portfólio multi-cloud de Waldemar Maldonado (`wmtechti`), Fase 2 AWS, construída em 4 sub-atividades: scaffold/governança, núcleo Service Desk + Docker, Terraform AWS (ECS Fargate/ALB/ECR) e GitHub Actions + este README. A Fase 1 (Azure) está em `azure-enterprise-platform` e serve de referência de formato.

**Status:** código e pipelines prontos e validados localmente (`dotnet test`, `npm run build`, `docker compose` com `/health` 200, Terraform `fmt`/`validate`). **Nenhum `terraform apply` real foi executado** — o primeiro apply depende das credenciais/secrets do Waldemar (ver "Terraform" abaixo).

## Escopo e Contexto

- **Escopo/Objetivo:** plataforma corporativa de Service Desk (abertura, acompanhamento e histórico de chamados, anexos e autenticação JWT) como referência de arquitetura AWS — provisionável de forma reproduzível com Terraform, sem nenhum segredo no código (repo **público**: zero segredo, zero IP real).
- **Contexto/Utilidade/Necessidade:** demonstrar, de ponta a ponta, o caminho "código → container → ECR → ECS Fargate atrás de ALB, gerenciado por IaC" com segredos via Secrets Manager e pipelines manuais para infra/destroy — espelho AWS da Fase 1 Azure, base reutilizável para estimar/justificar migração multi-cloud no portfólio.
- **Stack utilizada:** .NET 8 (EF Core + Npgsql, Swagger/OpenAPI, JWT), React 19 + Vite 8 + TypeScript (nginx), PostgreSQL 16, Docker/Docker Compose, Terraform `>= 1.9` (provedor `hashicorp/aws ~> 5.0`), GitHub Actions, AWS (ECS Fargate, ALB, ECR, Secrets Manager, CloudWatch Logs, S3, VPC).
- **Banco de dados:** PostgreSQL — toggle `enable_managed_db`: `false` (padrão demo, custo zero de banco) usa um banco **externo** cuja connection string vai para o **Secrets Manager** (`TF_VAR_external_database_url`); `true` cria um **RDS PostgreSQL 16** (`db.t4g.micro`, não-público, SG só do ECS). Localmente, `docker compose` sobe um `postgres:16-alpine`.
- **Público-alvo:** demonstração educacional e portfólio multi-cloud — equipes de TI/suporte que precisam registrar e acompanhar chamados; avaliadores técnicos (revisão de arquitetura, IaC e CI/CD AWS).

## Arquitetura

```mermaid
flowchart LR
    User["Usuário (browser)"] --> ALB["ALB público :80<br/>listener HTTP"]
    ALB --> ECS["ECS Fargate — backend<br/>container :8080 · GET /health"]
    FE["Frontend React/Vite<br/>nginx (imagem no ECR —<br/>sem service próprio ainda)"]
    ECR["ECR<br/>servicedesk-backend / servicedesk-frontend"]
    ECR -->|"pull pela execution role"| ECS
    SM["Secrets Manager<br/>database-url / jwt-secret"] -->|"valueFrom (execution role)"| ECS
    ECS --> CW["CloudWatch Logs<br/>/ecs/servicedesk-aws"]
    ECS --> S3[("S3 anexos<br/>attachments")]
    ECS --> PG{"PostgreSQL"}
    PG -.->|"enable_managed_db=false<br/>external_database_url"| ExtDB[("Banco externo")]
    PG -.->|"enable_managed_db=true"| RDS[("RDS PostgreSQL 16<br/>db.t4g.micro")]
    VPC["VPC 10.0.0.0/16<br/>subnets públicas em ≥2 AZs + IGW<br/>(demo sem NAT Gateway)"] -.-> ALB
    VPC -.-> ECS

    FE -.->|"VITE_API_BASE_URL = DNS do ALB<br/>(build-time, ver deploy.yml)"| ALB
```

Fluxo resumido: o ALB público (listener `:80`) encaminha para o **ECS Fargate** (backend .NET na porta interna **8080**, health check `GET /health` do target group); a imagem vem do **ECR** (repo criado pelo Terraform); connection string e segredo JWT chegam via **Secrets Manager** (`valueFrom`, execution role); logs vão para **CloudWatch**; anexos para o bucket **S3**; o banco é **externo** por padrão ou **RDS gerenciado** com `enable_managed_db=true`. O **frontend** é buildado com `VITE_API_BASE_URL` = DNS do ALB (embutido no build) e sua imagem é publicada no ECR, mas ainda **não tem service próprio** atrás do ALB nesta fase.

Detalhe de infra em [`infra/terraform/README.md`](infra/terraform/README.md).

## Estrutura do repositório

```
.
├── backend/                 # .NET 8 — ServiceDesk.sln (Api/Core/Infrastructure/Tests, 15 testes xUnit)
│   └── Dockerfile           # build context ./backend (multi-stage, porta 8080)
├── frontend/                # React 19 + Vite 8 + TS (build: tsc -b && vite build)
│   └── Dockerfile           # build context ./frontend (nginx, SPA fallback; ARG VITE_API_BASE_URL)
├── infra/terraform/         # Terraform AWS (aws ~5.0) — ver infra/terraform/README.md
├── .github/workflows/       # ci.yml, infra-apply.yml, infra-destroy.yml, deploy.yml
├── docker-compose.yml       # db + backend + frontend locais
├── .env.example             # template de variáveis (nunca commitar .env real)
├── PENDENCIAS.md            # checklist de pendências do repo
├── DIARIO_DESENVOLVIMENTO.md
└── AUTORIA_IA.md
```

## Rodar local

Pré-requisitos: Docker (com Compose v2). Nenhum SDK .NET/Node na máquina é necessário — testes/builds abaixo usam imagens Docker oficiais.

```sh
cp .env.example .env        # ajuste senhas/JWT se quiser (os defaults do compose já funcionam)
docker compose up --build -d
curl http://localhost:5000/health   # backend (200 Healthy; :8080 no container)
# frontend: http://localhost:5173/  (rotas /tickets e /login são placeholders)
docker compose down
```

Serviços: PostgreSQL 16 (`${DB_PORT:-5432}`, volume `pgdata`), backend em `http://localhost:5000`, frontend nginx em `http://localhost:5173` (o browser chama o backend em `VITE_API_BASE_URL=http://localhost:5000`, definido como build-arg no compose).

Alternativas sem Docker na máquina host (via imagens oficiais):

```sh
# Backend — testes usam EF Core InMemory, sem banco (15 testes)
docker run --rm -v "$PWD/backend:/src" -w /src mcr.microsoft.com/dotnet/sdk:8.0 \
  dotnet test -c Release ServiceDesk.sln

# Frontend (Node 22)
cd frontend && npm ci && npm run build            # sem script de testes; `npm run lint` existe (oxlint) mas não é gate de CI
```

## Terraform (AWS)

Código em `infra/terraform/` (provedor `aws ~> 5.0`; recursos, variáveis e outputs detalhados no README da pasta). **Nenhum `terraform apply` real foi executado na Fase 2** — só `fmt`/`validate` locais/CI. O primeiro apply real depende do bootstrap + secrets abaixo (decisão/custo do Waldemar).

### Validação sem credenciais (mesma do CI)

```sh
cd infra/terraform
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 init -backend=false -input=false
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 fmt -check -recursive
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 validate
# -> Success! The configuration is valid.
```

### Bootstrap do remote state S3 (uma vez, antes do primeiro apply compartilhado)

O backend em `versions.tf` está **comentado de propósito** (não há bucket real no repo). Para usar state remoto, crie uma vez bucket + tabela de lock e descomente/informe os valores:

```sh
# Uma vez só, com credenciais AWS do dono da conta (nome placeholder — escolher um único globalmente):
aws s3api create-bucket --bucket tfstate-aws-enterprise-platform --region us-east-1 \
  --create-bucket-configuration LocationConstraint=us-east-1
aws dynamodb create-table --table-name tfstate-lock --region us-east-1 \
  --billing-mode PAY_PER_REQUEST \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH
# Anotar como Variables do GitHub Actions (ver tabela abaixo):
#   TF_BACKEND_BUCKET=tfstate-aws-enterprise-platform
#   TF_BACKEND_KEY=aws-enterprise-platform/terraform.tfstate
#   TF_BACKEND_REGION=us-east-1
#   TF_BACKEND_DYNAMODB_TABLE=tfstate-lock
```

Sem essas variáveis, `infra-apply.yml` roda `terraform init -backend=false` (validação/plano efêmero, sem state compartilhado) — comportamento documentado no cabeçalho do workflow.

### Apply real (passo a passo)

```sh
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # gitignored — nunca commitar valores reais; só nomes/região

export TF_VAR_aws_region='us-east-1'
export TF_VAR_enable_managed_db='false'        # ou 'true' para criar o RDS
export TF_VAR_external_database_url='Host=...;Port=5432;Database=...;Username=...;Password=...'  # só quando false
export TF_VAR_jwt_secret='...'                 # segredo JWT (>= 32 caracteres)
# só quando enable_managed_db=true:
# export TF_VAR_db_password='...'

terraform init -input=false   # (+ -backend-config=... se o backend S3 estiver descomentado)
terraform fmt -check -diff && terraform validate
terraform plan  -out=tfplan
terraform apply tfplan

curl "http://$(terraform output -raw alb_dns_name)/health"   # backend atrás do ALB
terraform output ecr_repository_url                          # destino do push de imagens (deploy.yml)
```

- **`enable_managed_db=false` (padrão):** banco externo; `external_database_url` é gravada no Secrets Manager (`database-url`) e injetada na task como `ConnectionStrings__DefaultConnection` via `valueFrom`.
- **`enable_managed_db=true`:** cria RDS PostgreSQL 16 (`db.t4g.micro`, `publicly_accessible=false`, SG só do `ecs-sg`); exige `TF_VAR_db_password`. Atenção: com `true`, a connection string da task continua vindo do secret `database-url` (ver nota em `app.tf`) — provisionar a connection string do RDS ali é trabalho futuro.
- **Variáveis sensíveis (`TF_VAR_*`):** `TF_VAR_external_database_url`, `TF_VAR_jwt_secret`, `TF_VAR_db_password` — sempre via ambiente/GitHub Secrets, nunca em arquivo commitado. Com valor vazio, o apply cria só a *shell* do secret no Secrets Manager.
- **Outputs úteis:** `ecr_repository_url`, `alb_dns_name`, `ecs_cluster_name`, `ecs_service_name`, `s3_bucket_name` (ver `outputs.tf`); o `infra-apply.yml` os publica no step summary após um apply confirmado.
- **Destroy:** `terraform destroy` local ou o workflow `infra-destroy.yml` (exige digitar exatamente `destroy`). Secrets têm `recovery_window_in_days=0` e o RDS pula snapshot final (demo) para facilitar teardown/recreate.

### Caveats / limitações da demo

- **Subnets públicas sem NAT Gateway:** VPC com subnets públicas em ≥2 AZs + IGW e tasks Fargate com IP público (`assign_public_ip=true`) para evitar o custo do NAT (~US$ 32/mês/AZ parado). Hardening futuro: subnets privadas + NAT/VPC endpoints.
- **Frontend sem service próprio:** só o backend está atrás do ALB (Sub-3). A imagem do frontend vai para o ECR no `deploy.yml`, mas não há task/service/rota para ela ainda — e `VITE_API_BASE_URL` é embutido no build, então servir o frontend exige build contra o DNS do ALB (ou um domínio estável).
- **HTTP sem HTTPS/ACM:** listener `:80` sem certificado — demo descartável, não usar com dados reais.
- **Repo ECR do frontend não é gerenciado pelo Terraform:** `ecr.tf` (Sub-3) cria só `servicedesk-backend`. O `deploy.yml` publica em `servicedesk-frontend` (var `AWS_ECR_REPOSITORY_FRONTEND`) no mesmo registry — é preciso criar esse repo uma vez (`aws ecr create-repository --repository-name servicedesk-frontend`) ou estender o Terraform; a Sub-4 não alterou o Terraform validado de propósito.
- **Primeiro apply é do Waldemar:** nenhum recurso AWS real foi provisionado; secrets reais, bootstrap S3/DynamoDB e a conta/região são decisão dele.

## GitHub Actions

| Workflow | Trigger | Objetivo |
|---|---|---|
| `ci.yml` | `push`/`pull_request` em `main` | Backend: `dotnet restore/build/test` Release (.NET 8, 15 testes InMemory). Frontend: `npm ci` + `npm run build` (Node 22, cache npm). Docker: build das duas imagens sem push. Terraform: `fmt -check`, `init -backend=false`, `validate`. Sem lint como gate. |
| `infra-apply.yml` | manual (`workflow_dispatch`) | `fmt`/`validate`/`plan` sempre; `apply` somente com `confirm_apply=true`. Inputs `region`/`enable_managed_db` (fallback `vars.TF_ENABLE_MANAGED_DB`). Init com backend S3 se `vars.TF_BACKEND_BUCKET` estiver setado, senão `-backend=false`. Outputs (ECR/ALB) no step summary. Environment `production`. |
| `infra-destroy.yml` | manual (`workflow_dispatch`) | Exige digitar exatamente `destroy` no input `confirm` (falha cedo se diferente). `plan -destroy` + apply do plano. Mesmo auth/init do apply. Environment `production`. |
| `deploy.yml` | manual ou tag `v*` | Build + push backend/frontend ao ECR (tags `:<tag>` e `:latest`), registra **nova revision** da task definition com a nova imagem, atualiza o ECS service, espera estabilizar e faz smoke `GET /health` no ALB. Frontend vai ao ECR mas sem service próprio (ver caveats). |

### Autenticação AWS nos workflows: OIDC (preferido) ou chaves (fallback)

Todos os workflows usam `aws-actions/configure-aws-credentials@v4` com `id-token: write`:

- **Preferido (OIDC):** crie um IAM role confiável para este repo (trust `token.actions.githubusercontent.com`, `sub` do repo/branch) e cadastre seu ARN em **Variables → `AWS_OIDC_ROLE_ARN`**; deixe os secrets de chave vazios.
- **Fallback (chaves):** cadastre **Secrets → `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`** de um IAM user restrito aos recursos deste projeto e deixe `AWS_OIDC_ROLE_ARN` vazio.

Configure **um** dos métodos. Nunca commitar chaves/ARNs reais — este README usa só placeholders.

### GitHub Secrets (valores reais só aqui — nunca no código)

Settings → Secrets and variables → Actions → **Secrets**:

| Nome | Usado por | Como obter / valor |
|---|---|---|
| `AWS_ACCESS_KEY_ID` | fallback de auth em `infra-apply.yml`, `infra-destroy.yml`, `deploy.yml` | Access key do IAM user restrito ao projeto (só se **não** usar OIDC). |
| `AWS_SECRET_ACCESS_KEY` | fallback de auth (idem) | Secret key correspondente. |
| `TF_VAR_external_database_url` | infra workflows (`TF_VAR_external_database_url`) | Connection string do PostgreSQL externo (usada quando `enable_managed_db=false`); vai para o Secrets Manager pelo Terraform. |
| `TF_VAR_jwt_secret` | infra workflows (`TF_VAR_jwt_secret`) | Segredo de assinatura JWT do backend (≥ 32 caracteres). |
| `TF_VAR_db_password` | infra workflows (`TF_VAR_db_password`) | Senha do master do RDS (só quando `enable_managed_db=true`). |

### GitHub Variables (não-secretas)

Settings → Secrets and variables → Actions → **Variables**:

| Nome | Usado por | Exemplo (placeholder) |
|---|---|---|
| `AWS_REGION` | todos os workflows AWS (`aws-region` + `TF_VAR_aws_region`) | `us-east-1` |
| `AWS_OIDC_ROLE_ARN` | auth OIDC preferida nos 3 workflows manuais/deploy | `arn:aws:iam::<conta>:role/github-actions-aws-enterprise-platform` |
| `AWS_ECR_REPOSITORY_BACKEND` | `deploy.yml` | `servicedesk-backend` (default do workflow se vazio; = `var.ecr_repository_name`) |
| `AWS_ECR_REPOSITORY_FRONTEND` | `deploy.yml` | `servicedesk-frontend` (default do workflow se vazio; repo precisa existir no ECR) |
| `AWS_ECS_CLUSTER` | `deploy.yml` | `servicedesk-aws-dev-cluster` (terraform output `ecs_cluster_name`) |
| `AWS_ECS_SERVICE` | `deploy.yml` | `servicedesk-aws-dev-backend` (terraform output `ecs_service_name`) |
| `VITE_API_BASE_URL` | `deploy.yml` (build-arg do frontend + smoke `/health`) | `http://<alb_dns_name>` (terraform output `alb_dns_name`, ex.: `http://servicedesk-aws-dev-alb-123456789.us-east-1.elb.amazonaws.com`) |
| `TF_ENABLE_MANAGED_DB` | infra workflows (`TF_VAR_enable_managed_db`) | `false` |
| `TF_BACKEND_BUCKET` | infra workflows (`-backend-config bucket`) | `tfstate-aws-enterprise-platform` (vazio = `-backend=false`) |
| `TF_BACKEND_KEY` | infra workflows (`-backend-config key`) | `aws-enterprise-platform/terraform.tfstate` |
| `TF_BACKEND_REGION` | infra workflows (`-backend-config region`) | `us-east-1` |
| `TF_BACKEND_DYNAMODB_TABLE` | infra workflows (`-backend-config dynamodb_table`) | `tfstate-lock` |

Os nomes acima são exatamente os referenciados nos workflows (`secrets.*`/`vars.*`) — nenhum outro secret/variable é necessário.

## Segurança

- Nunca commitar `.env`, `*.tfvars` (nem `terraform.tfvars`) — ambos estão no `.gitignore`; só templates `*.example` com placeholders são versionados. Este é um repo **público**: nenhum segredo, IP real ou ARN real no código/histórico.
- Segredos reais vivem em GitHub Secrets e, em runtime AWS, no **Secrets Manager**, referenciados pela task ECS via `valueFrom`/execution role — nunca em variáveis de ambiente em texto puro na task definition.
- Workflows de infra/deploy são **manuais** (e o destroy exige confirmação digitada); o CI não tem acesso a nenhuma credencial AWS.
- O plan do `infra-apply.yml` é salvo como artefato e o apply (quando confirmado) aplica exatamente esse plano — o que foi revisado é o que é aplicado.

## Autoria e transparência de IA

Desenvolvido com assistência de IA (Claude Code/OmniRoute + orquestração Antigravity) — registro completo de agente/modelo/escopo em [`AUTORIA_IA.md`](AUTORIA_IA.md), conforme a Portaria CNPq nº 3.004/2026. Este README não duplica o registro; a fonte é o `AUTORIA_IA.md`.

## Status — Fase 2

Sub-atividades 1–4 concluídas: scaffold/governança → núcleo Service Desk + Docker validado localmente → Terraform AWS validado (`fmt`/`validate`, sem apply) → GitHub Actions + este README.

**Pendências abertas (só humanos):** primeiro `terraform apply` real; criar secrets/variables no GitHub (OIDC role ou chaves de fallback + `TF_VAR_*`); bootstrap do backend S3/DynamoDB; criar o repo ECR `servicedesk-frontend` (ou estendê-lo no Terraform); definir `AWS_ECS_CLUSTER`/`AWS_ECS_SERVICE`/`VITE_API_BASE_URL` a partir dos outputs do primeiro apply. Decisões de conta/região/custo são do Waldemar.

**Próximos passos sugeridos:** apply real + primeiro deploy via `deploy.yml`; service/rota próprios para o frontend (com build contra o DNS final); HTTPS com ACM; subnets privadas + NAT; connection string do RDS gerenciado ligada à task.

---
Status badges: nenhum badge com workflow ID falso — conferir o CI em **Actions** (workflow `CI`).
