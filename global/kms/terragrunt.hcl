# Clé de chiffrement du compte (base RDS, alertes SNS).
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/kms"
}

inputs = {
  name = "sitinfra"
}
