variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "service_account_name" {
  type        = string
  description = "AWS EKS EBS CSI AddOn namespace"
}

variable "service_account_role_name" {
  type        = string
  description = "AWS EKS service account role name"
}

variable "service_account_role_iam_policies" {
  type        = list(string)
  description = "AWS EKS service account role IAM policy ARNs"
}

variable "service_account_namespace" {
  type        = string
  description = "AWS EKS service account namespace"
}

variable "cluster_openid_connect_provider_url" {
  type        = string
  description = "AWS EKS OIDC URL"
}

variable "cluster_endpoint" {
  type        = string
  description = "AWS EKS Cluster endpoint"
}
