module "certificate" {
  source = "../../../modules/acm"

  domain_name = var.domain_name
  zone_id     = var.zone_id
}

# HTTPS sur le load balancer public, avec le certificat.
resource "aws_lb_listener" "https" {
  load_balancer_arn = var.alb_arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = module.certificate.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = var.target_group_arn
  }
}

# app.exemple.com -> load balancer public.
resource "aws_route53_record" "app" {
  zone_id = var.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}

module "waf" {
  source = "../../../modules/waf"

  name    = "${var.name}-waf"
  alb_arn = var.alb_arn
}
