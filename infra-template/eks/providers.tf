provider "aws" {
  region = "us-east-1"
}

terraform {
  backend "s3" {
    profile        = "build"
    bucket         = "ngem-ops-infra"
    key            = "infra/terraform/qa/eks/state/ngem-ops-qa-cluster.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "ngem-ops-infra-remote-state"
  }
}
