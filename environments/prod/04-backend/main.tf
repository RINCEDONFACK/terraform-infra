module "alb" {
  source = "../../../modules/alb"

  name              = "${var.name}-backend"
  internal          = true
  vpc_id            = var.vpc_id
  subnet_ids        = var.subnet_ids
  security_group_id = var.alb_sg_id
  target_port       = 80      # Traefik, installé par Ansible
  health_check_path = "/ping" # répond 200 dès que Traefik tourne
  logs_bucket       = var.logs_bucket
}

module "servers" {
  source = "../../../modules/compute-asg"

  name              = "${var.name}-backend"
  subnet_ids        = var.subnet_ids
  security_group_id = var.servers_sg_id
  target_group_arn  = module.alb.target_group_arn
  instance_type     = var.instance_type
  min_size          = var.min_size
  max_size          = var.max_size
  ssh_public_key    = var.ssh_public_key
  secret_arns       = [var.db_secret_arn]
}

# Réglages pour l'application (le mot de passe reste dans Secrets Manager).
resource "aws_ssm_parameter" "settings" {
  for_each = {
    DB_HOST       = var.db_host
    DB_SECRET_ARN = var.db_secret_arn
  }

  name  = "${module.servers.parameter_path}${each.key}"
  type  = "String"
  value = each.value
}
