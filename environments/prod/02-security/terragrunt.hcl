# Sécurité : les security groups, le bastion et le bucket des journaux (code dans main.tf).
include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "network" {
  config_path = "../01-network"
}

inputs = {
  vpc_id         = dependency.network.outputs.vpc_id
  app_subnet_ids = dependency.network.outputs.app_subnet_ids
}
