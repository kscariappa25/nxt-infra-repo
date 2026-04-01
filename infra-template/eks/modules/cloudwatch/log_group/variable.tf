variable "log_group_name" {
  type        = string
  description = "AWS cloudwatch log group name"
}

variable "log_types" {
  type        = list(string)
  description = "AWS EKS cluster log types"
  default = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]
}

variable "retention_period_in_days" {
  type        = string
  description = "AWS cloudwatch group cluster logs retention period"
  default     = 0
}

variable "log_storage_class" {
  type        = string
  description = "AWS cloudwatch log group cluster logs S3 bucket storage class."
  default     = "INFREQUENT_ACCESS"
}

variable "log_group_tags" {
  type        = map(string)
  description = "AWS cloudwatch log group tags."
}
