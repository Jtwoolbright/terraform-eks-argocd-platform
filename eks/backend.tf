terraform {
  backend "s3" {
    bucket         = "<your-bucket>" 
    key            = "eks/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}