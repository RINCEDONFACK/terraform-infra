variable "domain_name" {
  description = "Nom de domaine du certificat, par exemple app.exemple.com."
  type        = string
}

variable "zone_id" {
  description = "Zone Route53 où écrire l'enregistrement de validation."
  type        = string
}
