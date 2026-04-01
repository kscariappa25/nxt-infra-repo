output "arn" {
  description = "AWS EKS cluster ARN"
  value       = try(aws_eks_node_group.cluster_node_group.arn, null)
}
