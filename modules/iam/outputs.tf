output "role_arns" {
  description = "À mettre dans les variables AWS_PLAN_ROLE_ARN et AWS_APPLY_ROLE_ARN de GitHub."
  value       = { for name, role in aws_iam_role.this : name => role.arn }
}
