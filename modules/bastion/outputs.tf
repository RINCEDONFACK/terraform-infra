output "instance_id" {
  description = "Pour se connecter : aws ssm start-session --target <instance_id>"
  value       = aws_instance.this.id
}
