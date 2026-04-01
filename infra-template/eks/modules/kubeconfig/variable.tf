variable "region" {
  type        = string
  description = "AWS EKS cluster region"
}

variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "cluster_arn" {
  type        = string
  description = "AWS EKS cluster ARN"
}

variable "cluster_endpoint" {
  type        = string
  description = "AWS EKS cluster endpoint"
}

variable "cluster_auth_base64_data" {
  type        = string
  description = "AWS EKS cluster base64 auth data"
}
