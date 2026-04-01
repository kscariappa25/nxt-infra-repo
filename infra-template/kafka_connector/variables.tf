variable "worker_configuration_name" {
  type        = string
  description = "AWS MSK Worker Configuration Name"
  default     = "ngem-ops-msk-dev-worker-configurations"
}

variable "worker_properties_file" {
  type        = string
  description = "Path to the worker properties file"
  default     = "worker-config.properties"
}

variable "msk_cluster_bootstrap_servers" {
  type    = string
  default = ""
}

variable "subnet_ids" {
  type    = list(string)
  default = ["", "", ""]
}

variable "security_group_ids" {
  type    = list(string)
  default = [""]
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    application = "ngem-ops-dev"
  }
}

variable "aws_account_id" {
  type    = number
  default = ""
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = ""
}
