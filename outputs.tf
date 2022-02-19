output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "sns_topic_arn" {
  value = module.messaging.topic_arn
}

output "sqs_queue_url" {
  value = module.messaging.queue_url
}

output "database_endpoint" {
  value = module.database.endpoint
}

output "database_secret_arn" {
  value = module.database.secret_arn
}

output "database_subnet_group" {
  value = module.database.subnet_group
}

output "database_security_group_id" {
  value = module.database.security_group_id
}

output "recovery_vault_arn" {
  value = module.backup.recovery_vault_arn
}
