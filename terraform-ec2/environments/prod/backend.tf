terraform {
  backend "s3" {
    bucket       = "terraform-state-tesst"
    key          = "env/prod/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
