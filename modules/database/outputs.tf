output "instance_arn" {
  value = var.deployment_mode == "primary" ? aws_db_instance.main[0].arn : null
}

output "kms_key_arn" {
  value = var.deployment_mode == "primary" ? aws_kms_key.database[0].arn : null
}

output "endpoint" {
  value = try(aws_db_instance.main[0].address, null)
}

output "secret_arn" {
  value = var.deployment_mode == "primary" ? aws_cloudformation_stack.database_secret[0].outputs["SecretArn"] : null
}

output "subnet_group" {
  value = aws_db_subnet_group.main.name
}

output "security_group_id" {
  value = aws_security_group.database.id
}
