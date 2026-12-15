# DIARIO_DESENVOLVIMENTO.md

## 2026-12-15 — Sub-atividade 1: Scaffold & Governança (Fase 2 AWS)

**Contexto:** Inicialização do repositório público `wmtechti/aws-enterprise-platform` para a Fase 2 AWS do portfólio Multi-Cloud de Waldemar Maldonado (wmtechti), branch `main`, espelhando a Fase 1 Azure validada.

**O que foi feito:** Criação dos 5 arquivos de scaffold e governança — `.gitignore` adaptado para AWS (credenciais `.aws/`/`*.pem`, sem permitir `.env` real), `.env.example` com placeholders genéricos, `AUTORIA_IA.md`, `PENDENCIAS.md` (checklist Sub-atividades 1–4) e `DIARIO_DESENVOLVIMENTO.md` (este diário).

**Decisões:** Repositório público desde o início, sem segredos no código (apenas placeholders e GitHub Secrets). Reaproveitar núcleo validado da Fase 1 Azure (`backend/`, `frontend/`, `docker-compose.yml`) nas próximas sub-atividades.

**Pendências:** Sub-atividade 2 — Núcleo App + Docker (reaproveitamento e adaptação AWS Service Desk, com validações). Commit + push `main` ao concluir esta sub-atividade.

---
## 2026-12-15 — Sub-atividade 2: Núcleo Service Desk + Docker (Fase 2 AWS)

**Contexto:** Reaproveitamento do núcleo validado da Fase 1 Azure (`azure-enterprise-platform`) para iniciar a Fase 2 AWS, mantendo o namespace/lógica `ServiceDesk` sem reescrita.

**O que foi feito:** Rsync de `backend/`, `frontend/`, `docker-compose.yml` e `.dockerignore` da raiz Azure para este repo (excluindo `bin`/`obj`/`node_modules`/`dist`), incluindo `Dockerfiles` e `frontend/.gitignore` (sem conflito com o `.gitignore` AWS).

**Decisões:** Grep por `azure|AZURE|Key Vault|App Insights` retornou zero ocorrências em `backend`/`frontend`/`docker-compose.yml` — o código já era genérico (`DATABASE_URL`/`ConnectionStrings__DefaultConnection`, `Jwt__*` no compose, `/health` com `AddNpgSql`, portas 5000/5173/5432). Única adaptação infra: header no `docker-compose.yml` apontando produção para ECS Fargate/ALB/ECR/Secrets Manager (Terraform = Sub-atividade 3) + env `AWS_REGION` informacional no backend. Nenhuma mudança de lógica de negócio/testes.

**Validações (resultados reais):** `dotnet test` via Docker (`mcr.microsoft.com/dotnet/sdk:8.0`, `backend/ServiceDesk.sln`): 15 passed, 0 failed. `frontend`: `npm ci` (66 pacotes) + `npm run build` OK (83 módulos, `dist/` gerado e não commitado). `docker compose up --build -d`: db healthy, `curl http://localhost:5000/health` → HTTP 200 `Healthy` (frontend :5173 também 200); `docker compose down -v` encerrou containers/volume/rede com exit 0.

**Pendências:** Sub-atividade 3 — Terraform AWS em `infra/terraform/`; Sub-atividade 4 — GitHub Actions + README. Artefatos locais (`bin`/`obj` root-owned do teste Docker) ficam cobertos por `.gitignore` e não foram commitados.

---
