# Rôles que GitHub Actions utilise pour faire le plan et l'apply.
include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../modules/iam"
}

locals {
  repo = "RINCEDONFACK/terraform-infra"
}

inputs = {
  state_bucket     = include.root.locals.state_bucket
  state_lock_table = include.root.locals.state_lock_table

  roles = {
    # Plan : lecture seule, depuis n'importe quelle pull request.
    sitinfra-github-plan = {
      subject    = "repo:${local.repo}:pull_request"
      policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
    }
    # Apply : administrateur, seulement depuis l'environnement GitHub "prod" (protégé par une validation).
    sitinfra-github-apply-prod = {
      subject    = "repo:${local.repo}:environment:prod"
      policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
  }
}
