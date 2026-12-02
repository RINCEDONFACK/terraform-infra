output "address" {
  value = aws_db_instance.this.address
}

output "identifier" {
  value = aws_db_instance.this.identifier
}

output "master_user_secret_arn" {
  description = "Secret (Secrets Manager) qui contient l'utilisateur et le mot de passe."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
