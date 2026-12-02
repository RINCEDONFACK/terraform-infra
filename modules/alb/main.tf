resource "aws_lb" "this" {
  name                       = var.name
  internal                   = var.internal
  load_balancer_type         = "application"
  security_groups            = [var.security_group_id]
  subnets                    = var.subnet_ids
  drop_invalid_header_fields = true

  access_logs {
    bucket  = var.logs_bucket
    prefix  = var.name
    enabled = true
  }
}

# Les serveurs de l'Auto Scaling group s'inscrivent dans ce groupe cible.
resource "aws_lb_target_group" "this" {
  name     = var.name
  port     = var.target_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path    = var.health_check_path
    matcher = "200"
  }
}

# Port 80 : envoie aux serveurs, ou redirige vers HTTPS si redirect_to_https = true.
# L'écoute HTTPS (port 443) est créée dans la couche 06-edge, avec le certificat.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = var.redirect_to_https ? "redirect" : "forward"
    target_group_arn = var.redirect_to_https ? null : aws_lb_target_group.this.arn

    dynamic "redirect" {
      for_each = var.redirect_to_https ? [1] : []
      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}
