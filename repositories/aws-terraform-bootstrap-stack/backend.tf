terraform {
  # backend "s3" {
  #   bucket       = "PLACEHOLDER_S3_BACKEND_BUCKET"
  #   key          = "terraform-backend-infra/terraform.tfstate"
  #   region       = "PLACEHOLDER_AWS_REGION"
  #   use_lockfile = true
  #   encrypt      = true
  # }
}

/*
Note: The backend configuration is commented out for the initial local bootstrap.
After the first local apply creates the S3 state bucket, uncomment the backend block
and run `terraform init` to migrate local state into the S3 backend.
*/
