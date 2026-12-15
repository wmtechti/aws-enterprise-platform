output "ecr_repository_url" {
  description = "ECR repository URL (push target for the backend image)."
  value       = aws_ecr_repository.backend.repository_url
}

output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "ALB DNS name (backend reachable at http://<alb_dns_name>/health)."
  value       = aws_lb.main.dns_name
}

output "alb_listener_arn" {
  description = "ALB HTTP listener ARN."
  value       = aws_lb_listener.http.arn
}

output "ecs_cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.backend.name
}

output "s3_bucket_name" {
  description = "S3 bucket for ticket attachments."
  value       = aws_s3_bucket.attachments.bucket
}

output "secrets_manager_database_url_arn" {
  description = "Secrets Manager ARN for the database-url secret."
  value       = aws_secretsmanager_secret.database_url.arn
}

output "secrets_manager_jwt_secret_arn" {
  description = "Secrets Manager ARN for the JWT secret."
  value       = aws_secretsmanager_secret.jwt.arn
}

output "db_endpoint" {
  description = "Managed RDS endpoint (empty when enable_managed_db=false)."
  value       = var.enable_managed_db ? aws_db_instance.managed[0].endpoint : ""
}

output "connection_string_source" {
  description = "Where ConnectionStrings__DefaultConnection comes from (managed-rds, external-via-secrets-manager, or external-secret-shell-empty-until-populated)."
  value       = local.connection_string_source
}
