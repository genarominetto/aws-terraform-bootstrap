variable "github_owner" {
  description = "GitHub user or organization"
  type        = string
}

variable "github_owner_id" {
  description = "Numeric GitHub owner ID used in immutable OIDC subject claims"
  type        = string
}

variable "github_repository_pattern" {
  description = "Pattern for repositories under owner"
  type        = string
  default     = "*"
}

variable "github_role_name" {
  description = "IAM role name for GitHub Actions"
  type        = string
  default     = "github-actions-admin-role"
}

variable "github_role_description" {
  description = "IAM role description"
  type        = string
  default     = "Admin role for GitHub Actions via OIDC"
}

variable "github_audience" {
  description = "OIDC audience for GitHub tokens"
  type        = string
  default     = "sts.amazonaws.com"
}

variable "github_thumbprint" {
  description = "Root CA thumbprint for GitHub OIDC"
  type        = string
  default     = "6938fd4d98bab03faadb97b34396831e3780aea1"
}
