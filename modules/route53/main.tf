# Zone DNS du domaine. Ses serveurs de noms (output name_servers) sont à donner une fois au registrar.
resource "aws_route53_zone" "this" {
  name = var.zone_name

  lifecycle {
    prevent_destroy = true
  }
}
