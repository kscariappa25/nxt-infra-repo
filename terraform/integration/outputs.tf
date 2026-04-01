output "codebuild_project_arn" {
  description = "AWS CodeBuild project ARN"
  value       = module.codebuild_app_project.codebuild_project_arn
}

output "ecr_app_repo_arn" {
  description = "AWS ECR application repo ARN"
  value       = module.ngem_ops_ecr_app_repo.ecr_repo_arn
}

output "codebuild_role_arn" {
  description = "The ARN of the IAM role used by CodeBuild"
  value       = local.codebuild_role_arn
}

output "codepipeline_role_arn" {
  description = "Codepipeline Role ARN"
  value       = local.codepipeline_role_arn
}

output "cluster_name" {
  description = "EKS Cluster Name"
  value       = data.aws_eks_cluster.eks_cluster.name
}

output "service_account" {
  description = "Service Account"
  value       = local.service_account_name
}

output "service_account_role_name" {
  description = "Service account role name"
  value       = local.service_account_role_name
}

output "irsa_role_arn" {
  description = "IAM Role ARN"
  value       = aws_iam_role.irsa_role.arn
}

output "bitbucket_codeconnections_arn" {
  description = "Bitbucket Code Connections ARN"
  value       = local.bitbucket_codeconnection_arn
}
