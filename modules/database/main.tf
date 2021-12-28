resource "aws_kms_key" "database" {
  count = var.deployment_mode == "primary" ? 1 : 0

  description             = "RDS storage for ${var.regional_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.regional_name}-db"
  subnet_ids = var.private_subnet_ids
}

resource "aws_security_group" "database" {
  name        = "${var.regional_name}-database"
  description = "PostgreSQL access from EKS nodes"
  vpc_id      = var.vpc_id

  ingress {
    from_port = 5432
    to_port   = 5432
    protocol  = "tcp"
    security_groups = concat(
      [var.cluster_security_group_id],
      aws_security_group.database_rotation[*].id,
    )
  }
}

resource "aws_db_instance" "main" {
  count = var.deployment_mode == "primary" ? 1 : 0

  identifier             = "${var.regional_name}-db"
  engine                 = "postgres"
  engine_version         = "12.7"
  instance_class         = "db.t3.medium"
  allocated_storage      = 20
  max_allocated_storage  = 100
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.database[0].arn
  name                   = "app"
  username               = jsondecode(data.aws_secretsmanager_secret_version.database[0].secret_string)["username"]
  password               = jsondecode(data.aws_secretsmanager_secret_version.database[0].secret_string)["password"] #gitleaks:allow
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false
  multi_az               = true

  backup_retention_period   = 7
  backup_window             = "17:00-17:30"
  maintenance_window        = "sun:18:00-sun:19:00"
  copy_tags_to_snapshot     = true
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.regional_name}-final"

  lifecycle {
    # Secrets Manager owns password changes after creation.
    ignore_changes = [password]
  }
}
