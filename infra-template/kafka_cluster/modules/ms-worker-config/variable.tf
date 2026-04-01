variable "worker_configuration_name" {
  type        = string
  description = "AWS MSK Worker Configuration Name"
}

variable "worker_properties_file" {
  type        = string
  description = "Path to the worker properties file"
  default     = "worker-config.properties"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}
