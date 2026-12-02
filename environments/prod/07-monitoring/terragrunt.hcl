# Alertes par e-mail.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "../../../modules/monitoring"
}

dependency "database" {
  config_path = "../03-database"
}

dependency "backend" {
  config_path = "../04-backend"
}

dependency "frontend" {
  config_path = "../05-frontend"
}

dependency "kms" {
  config_path = "../../../global/kms"
}

inputs = {
  alert_emails                    = local.env.alert_emails
  kms_key_arn                     = dependency.kms.outputs.key_arn
  public_alb_arn_suffix           = dependency.frontend.outputs.alb_arn_suffix
  public_target_group_arn_suffix  = dependency.frontend.outputs.target_group_arn_suffix
  backend_alb_arn_suffix          = dependency.backend.outputs.alb_arn_suffix
  backend_target_group_arn_suffix = dependency.backend.outputs.target_group_arn_suffix
  db_identifier                   = dependency.database.outputs.identifier
}
