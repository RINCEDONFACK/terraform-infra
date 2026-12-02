variable "name" {
  description = "32 caractères maximum."
  type        = string
}

variable "internal" {
  description = "true = visible seulement dans le VPC, false = sur internet."
  type        = bool
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "target_port" {
  description = "Port de l'application sur les serveurs."
  type        = number
}

variable "health_check_path" {
  description = "Page que le load balancer appelle pour savoir si un serveur va bien."
  type        = string
  default     = "/health"
}

variable "redirect_to_https" {
  type    = bool
  default = false
}

variable "logs_bucket" {
  description = "Bucket S3 des journaux d'accès."
  type        = string
}
