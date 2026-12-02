variable "name" {
  type = string
}

variable "alb_arn" {
  description = "Load balancer public à protéger."
  type        = string
}

variable "rate_limit" {
  description = "Requêtes autorisées par adresse IP sur 5 minutes."
  type        = number
  default     = 2000
}
