variable "aws_region" {
  type    = string
  default = "eu-west-3"
}

variable "state_bucket" {
  description = "Même valeur que state_bucket dans root.hcl."
  type        = string
}

variable "lock_table" {
  description = "Même valeur que state_lock_table dans root.hcl."
  type        = string
  default     = "sitinfra-terraform-locks"
}
