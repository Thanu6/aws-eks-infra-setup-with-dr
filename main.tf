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

