terraform {
  backend "s3" {
    bucket         = "tf-starter-state"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tf-starter-locks"
    encrypt        = true
  }
}
