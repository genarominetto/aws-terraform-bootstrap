module "terraform_modules_bucket" {
  source = "./module"

  bucket_name        = var.modules_bucket_name
  versioning_enabled = var.modules_bucket_versioning_enabled
  expiration_days    = var.modules_bucket_expiration_days
}
