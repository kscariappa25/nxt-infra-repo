variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster name."
}

variable "queue_tags" {
  type        = map(string)
  description = "AWS EKS cluster preemption SQS queue tags."
}
