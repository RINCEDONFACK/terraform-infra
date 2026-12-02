variable "name" {
  type = string
}

variable "alert_emails" {
  type = list(string)
}

variable "kms_key_arn" {
  type = string
}

variable "public_alb_arn_suffix" {
  type = string
}

variable "public_target_group_arn_suffix" {
  type = string
}

variable "backend_alb_arn_suffix" {
  type = string
}

variable "backend_target_group_arn_suffix" {
  type = string
}

variable "db_identifier" {
  type = string
}
