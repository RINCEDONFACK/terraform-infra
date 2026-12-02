variable "bucket_name" {
  description = "Nom du bucket, unique dans tout AWS."
  type        = string
}

variable "expiration_days" {
  description = "Nombre de jours avant suppression des journaux."
  type        = number
  default     = 90
}
