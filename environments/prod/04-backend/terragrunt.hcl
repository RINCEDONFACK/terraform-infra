# Backend : load balancer interne et serveurs backend (code dans main.tf).
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

dependency "network" {
  config_path = "../01-network"
}

dependency "security" {
  config_path = "../02-security"
}

dependency "database" {
  config_path = "../03-database"
}

inputs = {
  vpc_id          = dependency.network.outputs.vpc_id
  subnet_ids      = dependency.network.outputs.app_subnet_ids
  alb_sg_id       = dependency.security.outputs.alb_internal_sg_id
  servers_sg_id   = dependency.security.outputs.backend_sg_id
  logs_bucket     = dependency.security.outputs.logs_bucket
  db_host         = dependency.database.outputs.address
  db_secret_arn   = dependency.database.outputs.master_user_secret_arn
  ssh_public_key  = local.env.ssh_public_key
  instance_type   = local.env.backend_instance_type
  min_size        = local.env.min_servers
  max_size        = local.env.max_servers
}
