provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  common_tags = merge(
    {
      Project     = "aws-enterprise-platform"
      Phase       = "2"
      Environment = var.environment
      ManagedBy   = "terraform"
    },
    var.tags,
  )

  name_prefix = "${var.project_name}-${var.environment}"

  # Spread the public subnets over at least 2 AZs (ALB requires >= 2).
  az_count            = min(var.public_subnet_count, length(data.aws_availability_zones.available.names))
  availability_zones  = slice(data.aws_availability_zones.available.names, 0, local.az_count)
  public_subnet_cidrs = [for i in range(local.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 1)]

  # When var.backend_image is empty, build the reference from the ECR repo
  # created by this module + image_tag. Sub-atividade 4 (deploy.yml) pushes
  # to ECR and is expected to supply the full reference (or just the tag).
  backend_image_full = var.backend_image != "" ? var.backend_image : "${aws_ecr_repository.backend.repository_url}:${var.image_tag}"

  # Secrets Manager versions are only written when a value was supplied;
  # empty means "create the (empty) secret shell now, populate it later"
  # (see secrets.tf). No real secret value ever lives in this codebase.
  external_secret_enabled = !var.enable_managed_db && var.external_database_url != ""
  jwt_secret_enabled      = var.jwt_secret != ""

  managed_connection_string = var.enable_managed_db ? "Host=${aws_db_instance.managed[0].address};Port=5432;Database=${var.db_name};Username=${var.db_username};Password=${var.db_password}" : ""

  connection_string_source = var.enable_managed_db ? "managed-rds" : (local.external_secret_enabled ? "external-via-secrets-manager" : "external-secret-shell-empty-until-populated")
}
