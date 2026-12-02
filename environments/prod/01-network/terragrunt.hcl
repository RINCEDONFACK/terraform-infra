# Réseau : VPC, sous-réseaux public / app / data, passerelles NAT.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "../../../modules/vpc"
}

inputs = {
  cidr_block         = local.env.vpc_cidr
  azs                = local.env.azs
  single_nat_gateway = local.env.single_nat_gateway
  # Les serveurs reçoivent le trafic des load balancers sur le port 80 (Traefik).
  app_port_range = { from = 80, to = 80 }
}
