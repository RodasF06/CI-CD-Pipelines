
terraform {
  required_version = ">= 1.14.8"

  backend "s3" {
    bucket       = "tfstate-cicd-pipeline-proyecto-01"
    key          = "terraform-packer-network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.42"
    }
  }
}

provider "aws" {
  region = var.region
}
