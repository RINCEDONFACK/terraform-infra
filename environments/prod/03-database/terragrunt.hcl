# Base PostgreSQL.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "../../../modules/rds"
}

dependency "network" {
  config_path = "../01-network"
}

dependency "security" {
  config_path = "../02-security"
}

dependency "kms" {
  config_path = "../../../global/kms"
}

inputs = {
  subnet_ids            = dependency.network.outputs.data_subnet_ids
  security_group_id     = dependency.security.outputs.database_sg_id
  kms_key_arn           = dependency.kms.outputs.key_arn
  instance_class        = local.env.db_instance_class
  allocated_storage     = local.env.db_allocated_storage
  max_allocated_storage = local.env.db_max_allocated_storage
  multi_az              = local.env.db_multi_az
  backup_retention_days = local.env.db_backup_retention_days
}
