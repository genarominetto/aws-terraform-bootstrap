############################################
# 1. GitHub OIDC Identity Provider
############################################

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = [var.github_audience]
  thumbprint_list = [var.github_thumbprint]
}

############################################
# 2. GitHub Actions Admin Role via OIDC
############################################

data "aws_iam_policy_document" "trust_oidc" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        # Legacy GitHub OIDC subject shape
        "repo:${var.github_owner}/${var.github_repository_pattern}:ref:refs/heads/*",
        "repo:${var.github_owner}/${var.github_repository_pattern}:ref:refs/tags/*",
        "repo:${var.github_owner}/${var.github_repository_pattern}:environment:*",

        # New immutable GitHub OIDC subject shape
        "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repository_pattern}@*:ref:refs/heads/*",
        "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repository_pattern}@*:ref:refs/tags/*",
        "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repository_pattern}@*:environment:*",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = [var.github_audience]
    }
  }
}

resource "aws_iam_role" "github_admin_role" {
  name                 = var.github_role_name
  assume_role_policy   = data.aws_iam_policy_document.trust_oidc.json
  description          = var.github_role_description
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "admin_access" {
  role       = aws_iam_role.github_admin_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
