variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "service_account_name" {
  type        = string
  description = "AWS EKS AddOn namespace"
}

variable "service_account_role_name" {
  type        = string
  description = "AWS EKS service account role name"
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

variable "service_account_helm_release_name" {
  type        = string
  description = "Helm release name"
}

variable "service_account_helm_release_namespace" {
  type        = string
  description = "Helm release namespace"
}
