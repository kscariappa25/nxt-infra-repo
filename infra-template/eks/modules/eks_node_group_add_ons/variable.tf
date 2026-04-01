variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "cluster_ebs_csi_add_on_role_arn" {
  type        = string
  description = "AWS EKS EBS CSI AddOn IAM Role ARN"
}
