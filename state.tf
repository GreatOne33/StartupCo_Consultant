terraform {
  backend "s3" {
    bucket         = "startupco-tf-bucket"
    key            = "global/s3/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "startupco-terraform-locks"

  }
}
