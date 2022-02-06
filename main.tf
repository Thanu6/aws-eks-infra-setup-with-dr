locals {
  regional_name = "${var.project_name}-${var.primary_region}"
}

module "network" {
  source = "./modules/network"

  regional_name = local.regional_name
  vpc_cidr      = var.vpc_cidr
}

