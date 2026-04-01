variable "region" {
  description = "Kafka Cluster AWS region"
  type        = string
}

variable "msk_cluster_name" {
  type        = string
  description = "AWS MSK cluster description."
}

variable "msk_cluster_kafka_version" {
  type        = string
  description = "AWS MSK cluster kafka version."
}

variable "msk_vpc_id" {
  type        = string
  description = "AWS MSK cluster VPC ID"
}

variable "msk_private_subnet_ids" {
  type        = list(string)
  description = "AWS MSK cluster Subnet ids"
}

variable "msk_private_cidr_blocks" {
  type        = list(string)
  description = "AWS MSK cluster private subnet blocks"
}

variable "msk_cluster_instance_type" {
  type        = string
  description = "Cluster EC2 server type."
}

variable "msk_cluster_ebs_storage_volume_size" {
  type        = string
  description = "Cluster EBS Storage volume size."
}

variable "number_of_broker_nodes" {
  description = "AWS MSK cluster number_of_broker_nodes"
}
