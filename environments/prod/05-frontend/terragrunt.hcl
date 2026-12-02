# Frontend : load balancer public et serveurs frontend (code dans main.tf).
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

dependency "backend" {
  config_path = "../04-backend"
}

inputs = {
  vpc_id            = dependency.network.outputs.vpc_id
  public_subnet_ids = dependency.network.outputs.public_subnet_ids
  app_subnet_ids    = dependency.network.outputs.app_subnet_ids
  alb_sg_id         = dependency.security.outputs.alb_public_sg_id
  servers_sg_id     = dependency.security.outputs.frontend_sg_id
  logs_bucket       = dependency.security.outputs.logs_bucket
  backend_url       = "http://${dependency.backend.outputs.alb_dns_name}"
  ssh_public_key    = local.env.ssh_public_key
  instance_type     = local.env.frontend_instance_type
  min_size          = local.env.min_servers
  max_size          = local.env.max_servers
}
