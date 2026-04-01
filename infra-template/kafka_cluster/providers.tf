provider "aws" {
  region = "us-east-1"
}

terraform {
  backend "s3" {
    profile        = "build"
    bucket         = "ngem-ops-infra"
    key            = "apps/terraform/QA/kafka/ngem-ops-msk-qa-cluster.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "ngem-ops-infra-remote-state"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
