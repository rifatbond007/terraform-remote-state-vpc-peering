# Backend blocks cannot use variables, so these values are written directly.
# bucket and dynamodb_table come from the outputs of ../backend.
terraform {
  backend "s3" {
    bucket         = "vpc-peering-lab-tfstate-505bf169"
    key            = "iac/vpc-peering/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "vpc-peering-lab-tf-lock"
    encrypt        = true
  }
}
