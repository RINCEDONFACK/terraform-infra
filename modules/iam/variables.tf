variable "roles" {
  description = "Nom du rôle => qui peut le prendre (subject) et ce qu'il peut faire (policy_arn)."
  type = map(object({
    subject    = string
    policy_arn = string
  }))
}

variable "state_bucket" {
  type = string
}

variable "state_lock_table" {
  type = string
}
