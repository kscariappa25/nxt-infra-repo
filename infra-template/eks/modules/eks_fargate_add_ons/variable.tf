variable "cluster_name" {
  type        = string
  description = "AWS EKS cluster Name"
}

variable "coredns_fargate_profile" {
  type        = string
  description = "AWS EKS cluster core dns addon fargate profile"
}
