# Sous-réseaux (privés, sans internet) où vit la base.
resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
}

# Oblige les connexions chiffrées (SSL).
resource "aws_db_parameter_group" "this" {
  name   = var.name
  family = "postgres16"

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }
}

resource "aws_db_instance" "this" {
  identifier     = var.name
  engine         = "postgres"
  engine_version = "16"
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage # le disque grandit tout seul jusqu'à cette taille
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  db_name  = var.database_name
  username = "app_admin"
  # Le mot de passe est créé et rangé par AWS dans Secrets Manager : il n'apparaît jamais dans le code.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  parameter_group_name   = aws_db_parameter_group.this.name
  vpc_security_group_ids = [var.security_group_id]
  publicly_accessible    = false

  multi_az                = var.multi_az # copie de secours dans une autre zone
  backup_retention_period = var.backup_retention_days
  copy_tags_to_snapshot   = true

  # Protège contre une suppression par erreur, et garde une dernière sauvegarde si on supprime quand même.
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final"
}
