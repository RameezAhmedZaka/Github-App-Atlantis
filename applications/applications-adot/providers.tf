provider "aws" {
  assume_role {
    role_arn = var.assume_role_arn
  }
  region = "us-east-1"
}

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=4.5.0"
    }
  }
}