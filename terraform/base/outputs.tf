output "artifacts_bucket_name" {
  description = "The name of the S3 bucket for CI/CD artifacts"
  value       = module.artifacts_bucket.bucket_name
}

output "codebuild_role_arn" {
  description = "The ARN of the IAM role used by CodeBuild"
  value       = module.codebuild_iam_role.iam_role_arn
}

output "codepipeline_role_arn" {
  description = "The ARN of the IAM role used by CodePipeline"
  value       = module.codepipeline_iam_role.iam_role_arn
}

output "codebuild_extended_permissions_policy_arn" {
  description = "AWS CodeBuild extended IAM permissions policy ARN"
  value       = aws_iam_policy.codebuild_extended_permissions_iam_policy.arn
}

output "codepipeline_extended_permissions_policy_arn" {
  description = "AWS CodePipeline extended IAM permissions policy ARN"
  value       = aws_iam_policy.codepipeline_extended_permissions_iam_policy.arn
}

output "codeartifact_domain" {
  description = "AWS CodeArtifact domain"
  value       = module.ngem_ops_codeartifact_domain.codeartifact_domain_url
}

output "codeartifact_python_repository_arn" {
  description = "AWS CodeArtifact python repository ARN"
  value       = module.ngem_ops_codeartifact_python_repository.codeartifact_repository_arn
}

output "codeartifact_token_refresh_lambda_arn" {
  description = "AWS CodeArtifact token refresh lambda ARN"
  value       = module.ngem_ops_codeartifact_token_refresh_lambda.aws_lambda_arn
}
