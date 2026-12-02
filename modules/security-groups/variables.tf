variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "frontend_port" {
  description = "Port où Traefik reçoit le trafic sur les serveurs frontend."
  type        = number
  default     = 80
}

variable "backend_port" {
  description = "Port où Traefik reçoit le trafic sur les serveurs backend."
  type        = number
  default     = 80
}
