terraform {
  backend "s3" {
    bucket       = "terraform-state-tesst"
    key          = "env/dev/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
