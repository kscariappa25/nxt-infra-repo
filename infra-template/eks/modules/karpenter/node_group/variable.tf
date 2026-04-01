variable "cluster_name" {
  type        = string
  description = "AWS EKS Cluster Name"
}

variable "cluster_subnet_ids" {
  type        = string
  description = "AWS EKS Cluster Subnet Ids"
}

variable "cluster_tags" {
  type        = map(string)
  description = "AWS EKS node group cluster tags"
}

variable "service_account_namespace" {
  type        = string
  description = "AWS EKS Fargate Karpenter service account namespace"
  default     = "karpenter"
}

variable "service_account_name" {
  type        = string
  description = "AWS EKS Fargate Karpenter service account"
}

variable "karpenter_controller_role_name" {
  type        = string
  description = "AWS EKS Fargate Karpenter service account controller role name."
}
