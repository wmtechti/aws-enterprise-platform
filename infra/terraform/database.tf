# Managed RDS PostgreSQL — ONLY when enable_managed_db = true.
# Default (false) uses an external database via Secrets Manager (see
# secrets.tf) — zero database cost, which is the Fase 2 demo default.

resource "aws_security_group" "rds" {
  count = var.enable_managed_db ? 1 : 0

  name        = "${local.name_prefix}-rds-sg"
  description = "RDS PostgreSQL: 5432 only from the ECS tasks security group."
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL only from ECS tasks"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    description = "Free egress"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-rds-sg"
  }
}

resource "aws_db_subnet_group" "managed" {
  count = var.enable_managed_db ? 1 : 0

  name       = "${local.name_prefix}-db-subnets"
  subnet_ids = aws_subnet.public[*].id

  tags = {
    Name = "${local.name_prefix}-db-subnets"
  }
}

resource "aws_db_instance" "managed" {
  count = var.enable_managed_db ? 1 : 0

  identifier             = "${local.name_prefix}-postgres"
  engine                 = "postgres"
  engine_version         = var.db_engine_version
  instance_class         = var.db_instance_class
  allocated_storage      = 20
  max_allocated_storage  = 100
  storage_type           = "gp3"
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.managed[0].name
  vpc_security_group_ids = [aws_security_group.rds[0].id]

  publicly_accessible     = false
  skip_final_snapshot     = true # demo: destroy without a final snapshot
  deletion_protection     = false
  backup_retention_period = 0

  tags = {
    Name = "${local.name_prefix}-postgres"
  }
}
