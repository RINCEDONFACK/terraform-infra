output "alb_arn" {
  value = module.alb.arn
}

output "alb_arn_suffix" {
  value = module.alb.arn_suffix
}

output "alb_dns_name" {
  value = module.alb.dns_name
}

output "alb_zone_id" {
  value = module.alb.zone_id
}

output "target_group_arn" {
  value = module.alb.target_group_arn
}

output "target_group_arn_suffix" {
  value = module.alb.target_group_arn_suffix
}
