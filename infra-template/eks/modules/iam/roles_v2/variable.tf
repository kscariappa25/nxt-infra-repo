variable "role_name" {
  type        = string
  description = "IAM Role name"
}

variable "assume_service" {
  type        = list(string)
  description = "IAM Role assume service name"
}

variable "iam_service_role_policy_arns" {
  type        = list(string)
  description = "IAM Role assume role policy arns"
}

variable "permissions_boundary" {
  type        = string
  description = "IAM role permission boundary"
  default     = null
}

variable "aws_openid_connect_provider_url" {
  type        = string
  description = "AWS EKS Cluster OIDC Connect Provider URL"
  default     = null
}
