variable "region" {
  description = "NGEM Kafka Service AWS region"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  type    = string
  default = "ngem-ops-msk-cluster"
}

variable "bastion_ami_id" {
  type        = string
  description = "AMI Id for AWS MSK EC2 bastion client."
}

variable "private_cidr_blocks" {
  type = list(string)
  default = [
    "10.60.219.0/26",
    "10.60.219.64/26",
    "10.60.219.128/26"
  ]
}

variable "bastion_client_instance_type" {
  type        = string
  default     = "t3.medium"
  description = "Bastion Client EC2 instance type."
}
