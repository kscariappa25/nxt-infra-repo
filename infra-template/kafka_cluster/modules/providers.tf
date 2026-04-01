provider "aws" {
  region = "us-east-1"
}

terraform {
  backend "s3" {
    bucket         = "ngem-ops-infra"
    key            = "/apps/terraform/nextgen-kafka-service.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "ngem-ops-infra-remote-state"
  }
}
