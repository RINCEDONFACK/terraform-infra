variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "kms_key_arn" {
  description = "Clé qui chiffre le disque de la base."
  type        = string
}

variable "instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "allocated_storage" {
  description = "Taille de départ du disque, en Go."
  type        = number
  default     = 50
}

variable "max_allocated_storage" {
  description = "Taille maximale du disque, en Go."
  type        = number
  default     = 200
}

variable "database_name" {
  type    = string
  default = "app"
}

variable "multi_az" {
  type    = bool
  default = true
}

variable "backup_retention_days" {
  type    = number
  default = 14
}
