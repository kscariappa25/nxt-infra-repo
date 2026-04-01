variable "cluster_name" {
  type        = string
  description = "AWS EKS Cluster Name"
}

variable "cluster_subnet_ids" {
  type        = list(string)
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

variable "karpenter_node_role_policies_arns" {
  type        = list(string)
  description = "AWS EKS Karpenter node role policies arns."
}

variable "karpenter_fargate_profile_pod_execution_role_arn" {
  type        = string
  description = "AWS EKS Karpenter pod execution role arn."
}
