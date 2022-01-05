output "instance_arn" {
  value = var.deployment_mode == "primary" ? aws_db_instance.main[0].arn : null
}

output "kms_key_arn" {
  value = var.deployment_mode == "primary" ? aws_kms_key.database[0].arn : null
}

