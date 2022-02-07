locals {
  regional_name = "${var.project_name}-${var.primary_region}"
}

module "network" {
  source = "./modules/network"

  regional_name = local.regional_name
  vpc_cidr      = var.vpc_cidr
}

module "eks" {
  source = "./modules/eks"

  regional_name      = local.regional_name
  private_subnet_ids = module.network.private_subnet_ids
}

module "messaging" {
  source = "./modules/messaging"

  regional_name = local.regional_name
}

module "database" {
  source = "./modules/database"

  regional_name             = local.regional_name
  deployment_mode           = var.deployment_mode
  vpc_cidr                  = var.vpc_cidr
  vpc_id                    = module.network.vpc_id
  private_subnet_ids        = module.network.private_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
}

module "backup" {
  source = "./modules/backup"

  providers = {
    aws          = aws
    aws.recovery = aws.recovery
  }

  regional_name        = local.regional_name
  project_name         = var.project_name
  recovery_region      = var.recovery_region
  deployment_mode      = var.deployment_mode
  database_arn         = module.database.instance_arn
  database_kms_key_arn = module.database.kms_key_arn
}
