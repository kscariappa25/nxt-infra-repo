terraform {
  required_version = ">= 1.8.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.74"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 1.0"
    }
  }
}
