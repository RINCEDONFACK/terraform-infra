output "autoscaling_group_name" {
  value = aws_autoscaling_group.this.name
}

output "parameter_path" {
  description = "Chemin SSM où mettre les réglages de l'application."
  value       = local.parameter_path
}
