# Zone DNS du domaine.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/route53"
}

inputs = {
  zone_name = "sitinfra.example.com" # à remplacer par le vrai domaine
}
