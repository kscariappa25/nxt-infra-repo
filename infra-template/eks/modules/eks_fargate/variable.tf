variable "fargate_profile_selector_namespace" {
  type        = string
  description = "AWS EKS cluster fargate profile selector namespace"
  default     = "default"
}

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

variable "resource_depends_on" {
  type        = list(string)
  description = "Resources depends on"
  default     = []
}

variable "fargate_pod_manager_policies" {
  type        = list(string)
  description = "AWS EKS Fargate node manager policies"
}

variable "cluster_node_group_subnet_id" {
  type        = string
  description = "AWS EKS Fargate node group subnet id"
}
