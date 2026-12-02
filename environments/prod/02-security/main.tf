data "aws_caller_identity" "current" {}

module "security_groups" {
  source = "../../../modules/security-groups"

  name   = var.name
  vpc_id = var.vpc_id
}

module "bastion" {
  source = "../../../modules/bastion"

  name              = "${var.name}-bastion"
  subnet_id         = var.app_subnet_ids[0]
  security_group_id = module.security_groups.bastion_sg_id
}

module "alb_logs" {
  source = "../../../modules/s3"

  bucket_name = "${var.name}-alb-logs-${data.aws_caller_identity.current.account_id}"
}
