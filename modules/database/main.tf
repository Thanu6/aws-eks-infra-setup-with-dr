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

