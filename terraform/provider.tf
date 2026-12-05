terraform {
  required_version = ">= 1.15"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Bucket dalam akaun sendiri (643254130249): versioning, Block Public Access
  # dan enkripsi AES256 sudah hidup. Key berasingan daripada latihan supaya
  # state projek tidak berkongsi dengan grafana/.
  backend "s3" {
    bucket       = "bootcamp-2026-safwan-643254130249-ap-southeast-1-an"
    key          = "final-project/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-southeast-1"

  default_tags {
    tags = {
      Project   = "devops-bootcamp-final"
      Owner     = "kengkorok"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
