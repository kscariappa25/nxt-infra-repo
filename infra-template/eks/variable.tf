variable "region" {
  type        = string
  description = "AWS EKS cluster region"
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  description = "AWS EKS cluster environment"
  default     = "development"
}

variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
  default     = "ngem-ops-app-eks-cluster"
}

variable "cluster_kubernetes_version" {
  type        = string
  description = "AWS EKS cluster version"
  default     = "1.31"
}

variable "cluster_security_group_ids" {
  type        = list(string)
  description = "AWS EKS cluster associated security group ids"
  default     = []
}

variable "cluster_node_group_subnet_id" {
  type        = string
  description = "AWS EKS cluster node group subnet id"
  default     = "subnet-06c849c745f709b6a"
}

variable "cloudwatch_log_group_log_types" {
  type        = list(string)
  description = "AWS EKS cluster log types"
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "cloudwatch_log_group_retention_period" {
  type        = string
  description = "AWS cloudwatch group cluster logs retention period"
  default     = 0
}

variable "cloudwatch_log_group_log_storage_class" {
  type        = string
  description = "AWS cloudwatch log group cluster logs S3 bucket storage class."
  default     = "INFREQUENT_ACCESS"
}

variable "cluster_environment" {
  type        = string
  description = "AWS EKS cluster environment name."
  default     = "development"
}

variable "cluster_version" {
  type        = string
  description = "AWS EKS cluster version."
  default     = "1.31"
}

variable "cluster_node_group_manager_role_name" {
  type        = string
  description = "AWS EKS cluster node group manager role name."
  default     = "ngem-ops-cluster-node-group-manager-role"
}

variable "cluster_node_group_name" {
  type        = string
  description = "AWS EKS cluster node group name"
  default     = "observability_node_group"
}

variable "cluster_node_group_role_policy_arns" {
  type        = list(string)
  description = "AWS EKS cluster node group role policy arns"
  default = [
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]
}

variable "ec2_ami_id" {
  type        = string
  description = "AWS EKS Cluster EC2 AMI Id"
  default     = "AL2_x86_64"
}

variable "node_group_ec2_instance_types" {
  type        = list(string)
  description = "AWS EKS Cluster EC2 instance types"
  default     = ["m5.2xlarge"]
}

variable "ec2_disk_size" {
  type        = string
  description = "AWS EKS Cluster Disk Size"
  default     = 30
}

variable "cluster_ebs_csi_add_on_role_name" {
  type        = string
  description = "AWS EKS EBS CSI AddOn IAM Role Name"
  default     = "ebs-csi-controller-sa-role"
}

variable "cluster_ebs_csi_add_on_iam_policies" {
  type        = list(string)
  description = "AWS EKS EBS CSI AddOn IAM Policy"
  default     = ["arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"]
}

variable "cluster_ebs_csi_addon_service_account_name" {
  type        = string
  description = "AWS EKS EBS CSI AddOn Service Account Name."
  default     = "ebs-csi-controller-sa"
}

variable "cluster_ebs_csi_addon_namespace" {
  type        = string
  description = "AWS EKS EBS CSI AddOn namespace"
  default     = "kube-system"
}

variable "cluster_node_group_ebs_availability_zones" {
  type        = list(string)
  description = "AWS EKS cluster node group EBS availability zones"
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "dynamodb_table_name" {
  type    = string
  default = "ngem-ops-infra-remote-state"
}

variable "cluster_external_secrets_add_on_role_name" {
  type        = string
  description = "AWS EKS External Secrets AddOn IAM Role Name"
  default     = "external-secrets-sa-role"
}
