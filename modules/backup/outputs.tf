output "recovery_vault_arn" {
  value = try(aws_backup_vault.recovery[0].arn, null)
}
