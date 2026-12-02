output "alb_public_sg_id" {
  value = module.security_groups.alb_public_sg_id
}

output "frontend_sg_id" {
  value = module.security_groups.frontend_sg_id
}

output "alb_internal_sg_id" {
  value = module.security_groups.alb_internal_sg_id
}

output "backend_sg_id" {
  value = module.security_groups.backend_sg_id
}

output "database_sg_id" {
  value = module.security_groups.database_sg_id
}

output "bastion_instance_id" {
  value = module.bastion.instance_id
}

output "logs_bucket" {
  value = module.alb_logs.bucket_id
}
