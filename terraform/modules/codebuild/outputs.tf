output "codebuild_project_arn" {
  description = "AWS CodeBuild project ARN"
  value       = aws_codebuild_project.codebuild_app_project.arn
}

output "codebuild_project_name" {
  description = "AWS CodeBuild project name"
  value       = aws_codebuild_project.codebuild_app_project.name
}
