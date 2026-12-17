terraform {
  backend "s3" {
    bucket = "ashutoshh-tf-test-bucket"
    key = "deepthi-remote/terraform.tfstate"
    encrypt = true
    region = "ap-south-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region_name
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}
