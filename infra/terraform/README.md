# infra/terraform — AWS ECS Fargate / ALB / ECR (Fase 2, Sub-atividade 3)

Terraform for the Service Desk backend on AWS: VPC (public subnets), ALB,
ECS Fargate service, ECR, S3 (attachments), Secrets Manager, CloudWatch
logs, and an optional managed RDS PostgreSQL.

> **No real secrets in code.** Secret *values* are never committed: set them
> in the environment (`TF_VAR_external_database_url`, `TF_VAR_jwt_secret`,
> `TF_VAR_db_password`) or in GitHub Secrets (Sub-atividade 4). An apply with
> empty secret vars creates only empty secret shells in Secrets Manager.

## Resources

| File | What |
|---|---|
| `versions.tf` | Terraform >= 1.9, `hashicorp/aws ~> 5.0`. Remote S3+DynamoDB backend shown **commented out** (not configured). |
| `main.tf` | `aws` provider (`var.aws_region`, default `us-east-1`), common `default_tags`, AZ lookup. |
| `network.tf` | VPC `10.0.0.0/16`, IGW, **public** subnets in >= 2 AZs (`map_public_ip_on_launch`), route `0.0.0.0/0` -> IGW, `alb-sg` (80 from anywhere), `ecs-sg` (8080 only from `alb-sg`). |
| `ecr.tf` | ECR repo (scan on push, MUTABLE tags) + simple lifecycle policy. |
| `secrets.tf` | Secrets Manager: `database-url`, `jwt-secret` (versions only when the sensitive var is non-empty). |
| `iam.tf` | ECS execution role (+ `AmazonECSTaskExecutionRolePolicy`, inline `secretsmanager:GetSecretValue` on those two secrets + log writes) and minimal task role. |
| `app.tf` | ECS cluster (Container Insights), Fargate task def (backend `:8080`, secrets via `valueFrom`, awslogs), ECS service, ALB + target group (`/health`, matcher 200) + listener `:80`. |
| `database.tf` | **Conditional** RDS PostgreSQL (`count` on `var.enable_managed_db`), SG allowing 5432 only from `ecs-sg`. |
| `storage.tf` | S3 attachments bucket (versioning on, all public access blocked). |
| `monitoring.tf` | CloudWatch log group `/ecs/servicedesk-aws` (retention `var.log_retention_days`, default 14). |

## Cost / demo decisions

- **Public subnets, no NAT Gateway.** Fargate tasks use
  `assign_public_ip = true` in public subnets, avoiding the NAT Gateway
  hourly + data-processing charge (~US$ 32/mo/AZ idle). Non-demo hardening:
  private subnets + NAT/VPC endpoints.
- **`enable_managed_db = false` (default).** Uses `external_database_url`
  (Secrets Manager) — zero database cost. Set `true` (+ `TF_VAR_db_password`)
  to create `db.t4g.micro` PostgreSQL 16 (`publicly_accessible = false`,
  `skip_final_snapshot = true` for demo teardown).
- **Frontend not deployed here yet.** Only the backend sits behind the ALB.
  The frontend is served in Sub-atividade 4/deploy (its `VITE_API_BASE_URL`
  is baked at build time, so it must be built against `alb_dns_name`).

## Validate locally (no AWS credentials, no apply)

```bash
cd infra/terraform
# via Docker if terraform is not installed on the host:
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 fmt -recursive
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 init -backend=false -input=false
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 validate
docker run --rm -v "$PWD:/tf" -w /tf hashicorp/terraform:1.9 fmt -check -recursive
```

## Real apply (requires AWS credentials + secrets)

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # gitignored; edit names/region only
export TF_VAR_external_database_url='Host=...;Port=5432;Database=...;Username=...;Password=...'
export TF_VAR_jwt_secret='...'                  # >= 32 chars
# only if enable_managed_db=true:
# export TF_VAR_db_password='...'
terraform init
terraform plan
terraform apply
curl "http://$(terraform output -raw alb_dns_name)/health"
```

Push the backend image to the ECR URL from `terraform output
ecr_repository_url` (Sub-atividade 4's `deploy.yml` automates this ECR
push + ECS service update and fills `backend_image`).

## Destroy

```bash
terraform destroy   # secrets have recovery_window_in_days=0; RDS skips final snapshot (demo)
```
