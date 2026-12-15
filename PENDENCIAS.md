# PENDENCIAS.md — Fase 2: AWS Enterprise Platform

Checklist das sub-atividades da Fase 2. Atualizar a cada sub-atividade concluída.
Referência validada: Fase 1 Azure em `/home/wmaldonado/lab/agents/azure-enterprise-platform`.

**Status Fase 2: EM ANDAMENTO** (Sub-atividade 1 concluída).

## Sub-atividades

- [x] **Sub-atividade 1 — Scaffold & Governança** (CONCLUÍDO)
  - [x] `.gitignore`
  - [x] `.env.example`
  - [x] `AUTORIA_IA.md`
  - [x] `PENDENCIAS.md`
  - [x] `DIARIO_DESENVOLVIMENTO.md`
  - [x] Commit + push `main`

- [ ] **Sub-atividade 2 — Núcleo App + Docker**
  - [ ] Reaproveitar `backend/`, `frontend/`, `docker-compose.yml` do `azure-enterprise-platform` (sem `bin`/`obj`/`node_modules`)
  - [ ] Adaptar para AWS Service Desk
  - [ ] Validar `dotnet test`
  - [ ] Validar `npm run build`
  - [ ] Validar `docker compose up --build -d` (`/health` 200) + `docker compose down`
  - [ ] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push

- [ ] **Sub-atividade 3 — Terraform AWS em `infra/terraform/`**
  - [ ] VPC com subnets públicas (sem NAT p/ demo)
  - [ ] ECR
  - [ ] ECS cluster/task/service Fargate
  - [ ] ALB + Target Group + Listener HTTP
  - [ ] S3
  - [ ] Secrets Manager
  - [ ] CloudWatch log group
  - [ ] Variável `enable_managed_db=false` + `external_database_url`
  - [ ] Quando `true`, `aws_db_instance` PostgreSQL
  - [ ] Validar `terraform fmt -check` + `terraform validate` via `hashicorp/terraform:1.9`
  - [ ] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push

- [ ] **Sub-atividade 4 — GitHub Actions + README.md**
  - [ ] `.github/workflows/ci.yml`
  - [ ] `.github/workflows/infra-apply.yml`
  - [ ] `.github/workflows/infra-destroy.yml`
  - [ ] `.github/workflows/deploy.yml` (ECS Fargate + ECR)
  - [ ] `README.md` completo (Escopo e Contexto, Mermaid AWS, instruções locais, lista exata Secrets/Variables)
  - [ ] Verificar `gh run list` do `ci.yml`
  - [ ] Atualizar `PENDENCIAS.md` + `DIARIO_DESENVOLVIMENTO.md` + commit + push

---

## Próxima ação
Concluir Sub-atividade 1 (scaffold & governança) e iniciar Sub-atividade 2 (Núcleo App + Docker).
