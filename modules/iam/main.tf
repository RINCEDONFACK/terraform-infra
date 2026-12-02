data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Permet à GitHub Actions de se connecter à AWS sans clé d'accès stockée (OIDC).
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# Un rôle par usage. "subject" dit quel workflow peut le prendre, par exemple
# repo:ORG/REPO:pull_request (les plans) ou repo:ORG/REPO:environment:prod (l'apply de prod).
resource "aws_iam_role" "this" {
  for_each = var.roles
  name     = each.key

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = { "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com" }
        StringLike   = { "token.actions.githubusercontent.com:sub" = each.value.subject }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each   = var.roles
  role       = aws_iam_role.this[each.key].name
  policy_arn = each.value.policy_arn
}

# Tous les rôles lisent et verrouillent l'état Terraform (même le rôle en lecture seule des plans).
resource "aws_iam_role_policy" "state" {
  for_each = var.roles
  role     = aws_iam_role.this[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = ["arn:aws:s3:::${var.state_bucket}", "arn:aws:s3:::${var.state_bucket}/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
        Resource = "arn:aws:dynamodb:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:table/${var.state_lock_table}"
      },
    ]
  })
}
