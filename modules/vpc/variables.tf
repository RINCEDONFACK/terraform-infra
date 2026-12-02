variable "name" {
  description = "Prefix of every resource name (e.g. sitinfra-prod)."
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR, a /16 (see docs/network-plan.md for the allocation per environment)."
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0)) && tonumber(split("/", var.cidr_block)[1]) == 16
    error_message = "cidr_block must be a valid /16."
  }
}

variable "azs" {
  description = "Availability zones, 2 or 3. One subnet of each tier per zone."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 3
    error_message = "Use 2 or 3 availability zones."
  }
}

variable "single_nat_gateway" {
  description = "One NAT gateway for all zones (cheaper, dev only) instead of one per zone (highly available)."
  type        = bool
  default     = false
}

variable "flow_logs_retention_days" {
  description = "CloudWatch retention of VPC flow logs."
  type        = number
  default     = 90
}

variable "flow_logs_kms_key_arn" {
  description = "KMS key encrypting the flow logs group. The key must allow logs.<region>.amazonaws.com."
  type        = string
  default     = null
}

variable "app_port_range" {
  description = "Ports the app tier serves on, opened in the app NACL from inside the VPC."
  type        = object({ from = number, to = number })
  default     = { from = 8080, to = 8081 }
}

variable "database_port" {
  description = "Port of the database, opened in the data NACL from the app subnets only."
  type        = number
  default     = 5432
}

variable "tags" {
  type    = map(string)
  default = {}
}
