variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster name"
}

variable "storage_class_availability_zones" {
  type        = list(string)
  description = "AWS EKS Cluster storage class subnet ids"
}

variable "ebs_csi_service_account_name" {
  type        = string
  description = "AWS EKS EBS CSI AddOn namespace"
}

variable "ebs_csi_service_account_role_name" {
  type        = string
  description = "AWS EKS service account role name"
}

variable "ebs_csi_service_account_role_iam_policies" {
  type        = list(string)
  description = "AWS EKS service account role IAM policy ARNs"
}

variable "ebs_csi_service_account_namespace" {
  type        = string
  description = "AWS EKS service account namespace"
}

variable "ebs_storage_class_name" {
  type        = string
  description = "AWS EKS Cluster storage class name"
}
