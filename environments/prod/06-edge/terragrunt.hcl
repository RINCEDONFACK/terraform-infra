# Entrée du site : certificat HTTPS, nom de domaine et pare-feu web (code dans main.tf).
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

dependency "frontend" {
  config_path = "../05-frontend"
}

dependency "zone" {
  config_path = "../../../global/route53"
}

inputs = {
  domain_name      = local.env.domain_name
  zone_id          = dependency.zone.outputs.zone_id
  alb_arn          = dependency.frontend.outputs.alb_arn
  alb_dns_name     = dependency.frontend.outputs.alb_dns_name
  alb_zone_id      = dependency.frontend.outputs.alb_zone_id
  target_group_arn = dependency.frontend.outputs.target_group_arn
}
