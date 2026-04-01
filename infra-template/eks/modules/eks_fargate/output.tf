output "aws_eks_core_dns_fargate_profile_arn" {
  value = aws_eks_fargate_profile.coredns_fargate_profile.arn
}

output "fargate_pods_execution_role_arn" {
  value = module.cluster_iam_fargate_pods_execution_role.iam_role_arn
}
