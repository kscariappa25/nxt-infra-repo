variable "msk_cluster_bootstrap_servers" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "aws_mskconnect_connector_name" {
  type = string
}
