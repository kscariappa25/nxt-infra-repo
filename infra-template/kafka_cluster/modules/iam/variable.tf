variable "aws_account_id" {
  type    = number
  default = "977099015378"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "worker_configuration_name" {
  type        = string
  description = "AWS MSK Worker Configuration Name"
  default     = "ngem-ops-msk-dev-worker-configurations"
}
