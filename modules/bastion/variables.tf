variable "name" {
  type = string
}

variable "subnet_id" {
  description = "Sous-réseau privé du bastion."
  type        = string
}

variable "security_group_id" {
  type = string
}
