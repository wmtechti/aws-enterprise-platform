# PENDENCIAS.md — Fase 2: AWS Enterprise Platform

Checklist das sub-atividades da Fase 2. Atualizar a cada sub-atividade concluída.
Referência validada: Fase 1 Azure em `/home/wmaldonado/lab/agents/azure-enterprise-platform`.

**Status Fase 2: CONCLUÍDA** (Sub-atividades 1–4 concluídas; apply real pendente do Waldemar).

## Sub-atividades

- [x] **Sub-atividade 1 — Scaffold & Governança** (CONCLUÍDO)
  - [x] `.gitignore`
  - [x] `.env.example`
  - [x] `AUTORIA_IA.md`
  - [x] `PENDENCIAS.md`
  - [x] `DIARIO_DESENVOLVIMENTO.md`
  - [x] Commit + push `main`

- [x] **Sub-atividade 2 — Núcleo App + Docker** (CONCLUÍDO)
  - [x] Reaproveitar `backend/`, `frontend/`, `docker-compose.yml` do `azure-enterprise-platform` (sem `bin`/`obj`/`node_modules`)
  - [x] Adaptar para AWS Service Desk
  - [x] Validar `dotnet test`
  - [x] Validar `npm run build`
  - [x] Validar `docker compose up --build -d` (`/health` 200) + `docker compose down`
  - [x] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push

- [x] **Sub-atividade 3 — Terraform AWS em `infra/terraform/`** (CONCLUÍDO)
  - [x] VPC com subnets públicas (sem NAT p/ demo)
  - [x] ECR
  - [x] ECS cluster/task/service Fargate
  - [x] ALB + Target Group + Listener HTTP
  - [x] S3
  - [x] Secrets Manager
  - [x] CloudWatch log group
  - [x] Variável `enable_managed_db=false` + `external_database_url`
  - [x] Quando `true`, `aws_db_instance` PostgreSQL
  - [x] Validar `terraform fmt -check` + `terraform validate` via `hashicorp/terraform:1.9`
  - [x] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push
  - [ ] Apply real contra AWS **pendente do Waldemar**: secrets reais via `TF_VAR_*`/GitHub Secrets + credenciais AWS (nenhum `plan`/`apply` rodado nesta sub-atividade)

- [x] **Sub-atividade 4 — GitHub Actions + README.md** (CONCLUÍDO)
  - [x] `.github/workflows/ci.yml`
  - [x] `.github/workflows/infra-apply.yml`
  - [x] `.github/workflows/infra-destroy.yml`
  - [x] `.github/workflows/deploy.yml` (ECS Fargate + ECR)
  - [x] `README.md` completo (Escopo e Contexto, Mermaid AWS, instruções locais, lista exata Secrets/Variables)
  - [x] Verificar `gh run list` do `ci.yml` (run 49568994212 `completed/success`)
  - [x] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push
  - [ ] Apply real / secrets reais / bootstrap S3+DynamoDB / repo ECR `servicedesk-frontend` **pendentes do Waldemar** (nenhum recurso AWS criado; ver README "Pendências abertas")

---

## Próxima ação
Fase 2 concluída (Sub-atividades 1–4). Pendências abertas são só humanas: primeiro `terraform apply` real, credenciais/secrets no GitHub (OIDC `AWS_OIDC_ROLE_ARN` preferido ou chaves fallback + `TF_VAR_*`), bootstrap do backend S3/DynamoDB, criar o repo ECR `servicedesk-frontend` e definir `AWS_ECS_CLUSTER`/`AWS_ECS_SERVICE`/`VITE_API_BASE_URL` a partir dos outputs — decisão do Waldemar.
