variable "cluster_name" {
  type        = string
  description = "AWS EKS Cluster Name"
}

variable "cluster_role_arn" {
  type        = string
  description = "AWS EKS Cluster Role ARN"
}

variable "cluster_node_group_subnet_id" {
  type        = string
  description = "AWS EKS Cluster node group subnet id"
}

variable "cluster_kubernetes_version" {
  type        = string
  description = "AWS EKS Cluster Kubernetes version"
}

variable "ec2_ami_id" {
  type        = string
  description = "AWS EKS Cluster EC2 AMI Id"
}

variable "ec2_disk_size" {
  type        = string
  description = "AWS EKS Cluster Disk Size"
}

variable "cluster_tags" {
  type        = map(string)
  description = "AWS EKS node group cluster tags"
}

variable "cluster_node_group_name" {
  type        = string
  description = "AWS EKS cluster node group name"
}

variable "cluster_node_group_manager_role_name" {
  type        = string
  description = "AWS EKS node group manager role name."
}

variable "cluster_node_group_role_policy_arns" {
  type        = list(string)
  description = "AWS EKS cluster node group role policy arns"
}

variable "cluster_node_group_ec2_instance_types" {
  type        = list(string)
  description = "AWS EKS cluster node group EC2 instance types"
}
