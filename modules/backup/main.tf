resource "aws_kms_key" "backup_primary" {
  count = var.deployment_mode == "primary" ? 1 : 0

  description             = "Primary backup vault for ${var.regional_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_kms_key" "backup_recovery" {
  provider = aws.recovery
  count    = var.deployment_mode == "primary" ? 1 : 0

  description             = "Recovery backup vault for ${var.project_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

