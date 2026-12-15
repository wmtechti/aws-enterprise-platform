variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used as prefix for resource names/tags."
  type        = string
  default     = "servicedesk-aws"
}

variable "environment" {
  description = "Environment name (e.g. dev, prod) used as suffix for resource names/tags."
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Additional tags merged over the common tags (Project/Phase/Environment/ManagedBy)."
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_count" {
  description = "Number of PUBLIC subnets (spread over at least 2 AZs). Demo mode: public subnets + Fargate assign_public_ip avoid NAT Gateway cost (see network.tf)."
  type        = number
  default     = 2

  validation {
    condition     = var.public_subnet_count >= 2
    error_message = "public_subnet_count must be >= 2 (ALB requires subnets in at least 2 AZs)."
  }
}

variable "ecr_repository_name" {
  description = "Name of the ECR repository for the backend image."
  type        = string
  default     = "servicedesk-backend"
}

variable "backend_image" {
  description = "Full backend container image reference. Empty (default) = ECR repository URL created by this module + image_tag. Sub-atividade 4 (deploy.yml) is expected to fill this (or push the tag) — never a real registry secret here."
  type        = string
  default     = ""
}

variable "frontend_image" {
  description = "Frontend image name (reserved for Sub-atividade 4/deploy; NOT deployed by this module yet — see app.tf decision note)."
  type        = string
  default     = ""
}

variable "image_tag" {
  description = "Tag appended to the ECR repository URL when var.backend_image is empty."
  type        = string
  default     = "latest"
}

variable "ecs_cpu" {
  description = "Fargate task CPU units for the backend task (valid Fargate combos with ecs_memory, e.g. 512 = 0.5 vCPU)."
  type        = string
  default     = "512"
}

variable "ecs_memory" {
  description = "Fargate task memory (MiB) for the backend task (e.g. 1024 = 1 GiB for cpu=512)."
  type        = string
  default     = "1024"
}

variable "desired_count" {
  description = "Desired number of backend ECS tasks behind the ALB."
  type        = number
  default     = 1
}

variable "log_retention_days" {
  description = "CloudWatch log retention (days) for the backend log group."
  type        = number
  default     = 14
}

variable "enable_managed_db" {
  description = "When true, create aws_db_instance PostgreSQL and build the connection string from it. When false (default/demo, zero DB cost), use external_database_url via Secrets Manager."
  type        = bool
  default     = false
}

variable "external_database_url" {
  description = "External PostgreSQL connection string used when enable_managed_db=false. Stored as a Secrets Manager secret_version only when non-empty. Never commit a real value; supply via TF_VAR_external_database_url or a gitignored tfvars."
  type        = string
  default     = ""
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT signing secret injected into the backend as Jwt__Secret via Secrets Manager. Written as a secret_version only when non-empty. Supply via TF_VAR_jwt_secret; never commit."
  type        = string
  default     = ""
  sensitive   = true
}

variable "db_engine_version" {
  description = "PostgreSQL engine version for the managed instance (only when enable_managed_db=true)."
  type        = string
  default     = "16"
}

variable "db_instance_class" {
  description = "Instance class for the managed PostgreSQL instance (only when enable_managed_db=true)."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_name" {
  description = "Database name on the managed PostgreSQL instance (only when enable_managed_db=true)."
  type        = string
  default     = "servicedesk"
}

variable "db_username" {
  description = "Master username for the managed PostgreSQL instance (only when enable_managed_db=true)."
  type        = string
  default     = "servicedeskadmin"
}

variable "db_password" {
  description = "Master password for the managed PostgreSQL instance (required when enable_managed_db=true, via TF_VAR_db_password). No default on purpose; never commit a real value."
  type        = string
  default     = null
  sensitive   = true
}
