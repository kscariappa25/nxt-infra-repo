variable "region" {
  description = "AWS MSK and related services AWS region."
  type        = string
  default     = ""
}

variable "msk_cluster_name" {
  description = "AWS MSK cluster name."
  type        = string
  default     = "ngem-ops-msk-qa-cluster"
}

variable "msk_cluster_kafka_version" {
  type        = string
  description = "AWS MSK cluster kafka version."
  default     = "3.6.0"
}

variable "msk_vpc_id" {
  type        = string
  description = "AWS MSK cluster VPC ID"
  default     = ""
}

variable "msk_private_subnet_ids" {
  type        = list(string)
  description = "AWS MSK cluster Subnet ids"
  default     = ["", "", ""]
}

variable "msk_private_cidr_blocks" {
  description = "AWS MSK cluster server EC2 AMI Id."
  type        = list(string)
  default     = ["", "", ""]
}

variable "msk_cluster_server_instance_type" {
  description = "AWS MSK cluster server EC2 instance type."
  type        = string
  default     = "kafka.t3.small"
}

variable "msk_cluster_ebs_storage_volume_size" {
  description = "AWS MSK cluster server EBS storage volume size."
  type        = string
  default     = "1000"
}

variable "msk_bastion_client_ami_id" {
  description = "AWS MSK cluster server EC2 AMI Id."
  type        = string
  default     = "ami-08d5d240610b61021"
}

variable "number_of_broker_nodes" {
  default     = "3"
  description = "AWS MSK cluster number_of_broker_nodes"
}

variable "tags" {
  type = map(string)
  default = {
    "application" = "ngem-ops-qa"
  }
}
