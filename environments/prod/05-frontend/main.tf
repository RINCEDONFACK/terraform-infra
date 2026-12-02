# HTTP est redirigé vers HTTPS ; l'écoute HTTPS est ajoutée par 06-edge.
module "alb" {
  source = "../../../modules/alb"

  name              = "${var.name}-frontend"
  internal          = false
  vpc_id            = var.vpc_id
  subnet_ids        = var.public_subnet_ids
  security_group_id = var.alb_sg_id
  target_port       = 80      # Traefik, installé par Ansible
  health_check_path = "/ping" # répond 200 dès que Traefik tourne
  redirect_to_https = true
  logs_bucket       = var.logs_bucket
}

module "servers" {
  source = "../../../modules/compute-asg"

  name              = "${var.name}-frontend"
  subnet_ids        = var.app_subnet_ids
  security_group_id = var.servers_sg_id
  target_group_arn  = module.alb.target_group_arn
  instance_type     = var.instance_type
  min_size          = var.min_size
  max_size          = var.max_size
  ssh_public_key    = var.ssh_public_key
}

# Le frontend appelle l'API du backend par le load balancer interne.
resource "aws_ssm_parameter" "settings" {
  for_each = {
    BACKEND_URL = var.backend_url
  }

  name  = "${module.servers.parameter_path}${each.key}"
  type  = "String"
  value = each.value
}
