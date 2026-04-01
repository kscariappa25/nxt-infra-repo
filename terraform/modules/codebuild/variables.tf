variable "aws_account_id" {
  description = "The AWS account ID"
  type        = string
}

variable "region" {
  type        = string
  description = "AWS pipeline region"
}

variable "codebuild_role_arn" {
  description = "CodeBuild IAM Role ARN"
  type        = string
}

variable "codebuild_artifacts_bucket_name" {
  description = "AWS S3 artifacts bucket name"
  type        = string
}

variable "codebuild_project_name" {
  description = "AWS CodeBuild project name"
  type        = string
}

variable "codebuild_ecr_repositories" {
  description = "AWS CodeBuild ECR repositories"
  type        = list(string)
}

variable "source_repo_branch" {
  description = "AWS CodeBuild Source Repo branch name"
  type        = string
}

variable "codebuild_project_tags" {
  description = "AWS CodeBuild tags"
  type        = map(string)
}

variable "source_code_repo" {
  description = "Source code repository URL"
  type        = string
}

variable "codebuild_buildspec_file_path" {
  description = "AWS CodeBuild build spec file path"
  type        = string
}

variable "codebuild_project_description" {
  description = "AWS CodeBuild project description"
  type        = string
  default     = "Application CodeBuild Project"
}

variable "codebuild_security_group_ids" {
  description = "AWS CodeBuild VPC config security group ids"
  type        = list(string)
  default     = []
}

variable "ecr_repo_name" {
  description = "AWS CodeBuild ECR repo name"
  type        = string
}

variable "codebuild_environment_variables" {
  description = "AWS CodeBuild Environment Variables"
  type        = map(string)
}

variable "source_codeconnections_arn" {
  description = "AWS Code Connections ARN"
  type        = string
}
