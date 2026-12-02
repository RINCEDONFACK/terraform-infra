# Configuration commune, incluse par chaque dossier de global/ et environments/.
# C'est le seul endroit où sont écrits le compte AWS, la région et l'emplacement de l'état Terraform.
locals {
  project          = "sitinfra"
  aws_region       = "eu-west-3" # Paris
  account_id       = "000000000000"                        # à remplacer par l'ID du compte AWS
  state_bucket     = "sitinfra-terraform-state-000000000000" # créé par bootstrap/remote-state
  state_lock_table = "sitinfra-terraform-locks"

  # environment vient de environments/prod/env.hcl ; les dossiers de global/ n'en ont pas.
  environment = try(read_terragrunt_config(find_in_parent_folders("env.hcl")).locals.environment, "global")
}

# Chaque dossier a son propre fichier d'état dans le bucket, par exemple prod/01-network/terraform.tfstate.
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket         = local.state_bucket
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    encrypt        = true
    dynamodb_table = local.state_lock_table
  }
}

# Écrit le fichier provider.tf dans chaque dossier : région, compte autorisé, et étiquettes mises sur toutes les ressources.
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region              = "${local.aws_region}"
      allowed_account_ids = ["${local.account_id}"]

      default_tags {
        tags = {
          Project     = "${local.project}"
          Environment = "${local.environment}"
          ManagedBy   = "terraform"
          Owner       = "platform-team"
          CostCenter  = "infra"
        }
      }
    }
  EOF
}

# Donné à chaque dossier : préfixe des noms des ressources, par exemple sitinfra-prod.
inputs = {
  name = "${local.project}-${local.environment}"
}
