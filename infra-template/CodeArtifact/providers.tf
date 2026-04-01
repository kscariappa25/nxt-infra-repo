provider "aws" {
  region = "us-east-1"
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.20.0"
    }
  }
}

terraform {
  backend "s3" {
    profile        = "build"
    bucket         = "ngem-ops-infra"
    key            = "infra/terraform/dev/codeartifact/state/ngem-ops-dev-artifact.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "ngem-ops-infra-remote-state"
  }
}
