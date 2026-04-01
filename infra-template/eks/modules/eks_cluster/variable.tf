variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "cluster_tags" {
  type        = map(string)
  description = "AWS EKS cluster tags"
}

variable "cluster_kubernetes_version" {
  type        = string
  description = "AWS EKS cluster version"
}

variable "enabled_cluster_log_types" {
  type        = list(string)
  description = "AWS EKS cluster log types"
}

variable "bootstrap_self_managed_addons_enabled" {
  type        = string
  description = "AWS EKS cluster managed addons enabled"
}

variable "cluster_security_group_ids" {
  type        = list(string)
  description = "AWS EKS cluster associated security group ids"
}

variable "cluster_endpoint_private_access" {
  type        = bool
  description = "Amazon EKS private API server endpoint."
  default     = false
}

variable "cluster_endpoint_public_access" {
  type        = bool
  description = "Amazon EKS public API server endpoint."
  default     = false
}

variable "cluster_service_role_iam_policy_name" {
  type        = string
  description = "Amazon EKS IAM policy name."
  default     = "AmazonEKSClusterPolicy"
}

variable "private_subnet_tag_key_name" {
  type        = string
  description = "VPC subnet tags key value name"
  default     = "type"
}

variable "private_subnet_tag_value_name" {
  type        = string
  description = "VPC subnet tags value name"
  default     = "private"
}

variable "public_subnet_tag_key_name" {
  type        = string
  description = "VPC subnet tags key value name"
  default     = "type"
}

variable "public_subnet_tag_value_name" {
  type        = string
  description = "VPC subnet tags value name"
  default     = "public"
}
