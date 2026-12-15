# Secrets Manager shells.
#
# SECURITY (do not weaken): no real secret value ever lives in this codebase.
# - The secret_version resources below use `count` gated on the sensitive var
#   being non-empty, so an apply with empty vars creates only the (empty)
#   secret shells and the task still boots (the app falls back to its
#   appsettings placeholder). Supply real values at apply time via
#   TF_VAR_external_database_url / TF_VAR_jwt_secret (CI GitHub Secrets ->
#   env TF_VAR_*, see README.md), never via a committed tfvars file.

resource "aws_secretsmanager_secret" "database_url" {
  name        = "${var.project_name}/${var.environment}/database-url"
  description = "PostgreSQL connection string for the Service Desk backend (external DB path)."
  # Demo-friendly: destroy/recreate without recovery window friction.
  recovery_window_in_days = 0

  tags = {
    Name = "${local.name_prefix}-database-url"
  }
}

# Written only when var.external_database_url is non-empty (and managed DB off).
resource "aws_secretsmanager_secret_version" "database_url" {
  count = local.external_secret_enabled ? 1 : 0

  secret_id     = aws_secretsmanager_secret.database_url.id
  secret_string = var.external_database_url
}

resource "aws_secretsmanager_secret" "jwt" {
  name                    = "${var.project_name}/${var.environment}/jwt-secret"
  description             = "JWT signing secret for the Service Desk backend (Jwt__Secret)."
  recovery_window_in_days = 0

  tags = {
    Name = "${local.name_prefix}-jwt-secret"
  }
}

# Written only when var.jwt_secret is non-empty.
resource "aws_secretsmanager_secret_version" "jwt" {
  count = local.jwt_secret_enabled ? 1 : 0

  secret_id     = aws_secretsmanager_secret.jwt.id
  secret_string = var.jwt_secret
}
