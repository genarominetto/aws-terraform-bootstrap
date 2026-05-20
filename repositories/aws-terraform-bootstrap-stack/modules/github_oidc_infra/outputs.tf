output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider"
  value       = aws_iam_openid_connect_provider.github.arn
}

output "github_oidc_role_arn" {
  description = "IAM role ARN to configure in GitHub Actions"
  value       = aws_iam_role.github_admin_role.arn
}
