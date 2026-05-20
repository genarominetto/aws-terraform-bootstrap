provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      project_url = var.project_url
    }
  }
}

module "remote_state_backend" {
  source = "./modules/remote_state_backend"

  tf_state_bucket_name               = "PLACEHOLDER_S3_BACKEND_BUCKET"
  tf_lock_table_name                 = "PLACEHOLDER_DYNAMODB_LOCKS_TABLE"
  noncurrent_version_expiration_days = 365 * 5
}

module "modules_bucket" {
  source = "./modules/modules_bucket"

  modules_bucket_name               = "PLACEHOLDER_S3_MODULES_BUCKET"
  modules_bucket_versioning_enabled = true
  modules_bucket_expiration_days    = 365 * 5
}

module "github_oidc_infra" {
  source = "./modules/github_oidc_infra"

  github_owner              = "PLACEHOLDER_GITHUB_USER_IDENTIFIER"
  github_repository_pattern = "*"
  github_role_name          = "github-actions-admin-role"
  github_role_description   = "Admin role for GitHub Actions via OIDC"
}
