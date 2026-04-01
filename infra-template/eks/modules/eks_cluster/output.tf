output "arn" {
  description = "AWS EKS cluster ARN"
  value       = try(aws_eks_cluster.ngem_ops_eks_cluster.arn, null)
}

output "cluster_openid_connect_provider_url" {
  description = "AWS EKS OIDC Provider ARN"
  value       = try(aws_eks_cluster.ngem_ops_eks_cluster.identity[0].oidc[0].issuer, null)
}

output "cluster_endpoint" {
  description = "AWS EKS cluster endpoint"
  value       = try(aws_eks_cluster.ngem_ops_eks_cluster.endpoint, null)
}

output "cluster_role_arn" {
  description = "AWS EKS cluster role ARN"
  value       = try(aws_eks_cluster.ngem_ops_eks_cluster.arn, null)
}

output "ngem_ops_cluster_private_subnet_ids" {
  description = "Aws EKS assigned Private subnets"
  value       = data.aws_subnets.ngem_ops_cluster_private_subnets.ids
}

output "ngem_ops_cluster_public_subnet_ids" {
  description = "Aws EKS assigned Public subnets"
  value       = data.aws_subnets.ngem_ops_cluster_public_subnets.ids
}
