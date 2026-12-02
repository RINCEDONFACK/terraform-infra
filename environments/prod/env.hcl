# Les valeurs de l'environnement prod. Les dossiers 01 à 07 les lisent.
locals {
  environment = "prod"

  # Réseau
  vpc_cidr           = "10.30.0.0/16"
  azs                = ["eu-west-3a", "eu-west-3b"]
  single_nat_gateway = false # une passerelle NAT par zone : le site tient si une zone tombe

  # Base de données
  db_instance_class        = "db.t4g.medium"
  db_allocated_storage     = 50
  db_max_allocated_storage = 200
  db_multi_az              = true
  db_backup_retention_days = 14

  # Serveurs (Ubuntu 24.04, configurés ensuite par ansible-infra)
  backend_instance_type  = "t3.small"
  frontend_instance_type = "t3.small"
  min_servers            = 2
  max_servers            = 4
  ssh_public_key         = "ssh-ed25519 AAAA...remplacer-par-ta-cle-publique"

  # Site et alertes
  domain_name  = "app.sitinfra.example.com"
  alert_emails = ["ops@sitinfra.example.com"]
}
