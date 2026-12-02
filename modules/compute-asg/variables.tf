variable "name" {
  type = string
}

variable "subnet_ids" {
  description = "Sous-réseaux privés où placer les serveurs."
  type        = list(string)
}

variable "security_group_id" {
  type = string
}

variable "target_group_arn" {
  description = "Groupe cible du load balancer où s'inscrivent les serveurs."
  type        = string
}

variable "ssh_public_key" {
  description = "Clé publique SSH utilisée par Ansible (contenu de ~/.ssh/id_ed25519.pub)."
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "min_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "secret_arns" {
  description = "Secrets que les serveurs ont le droit de lire."
  type        = list(string)
  default     = []
}
