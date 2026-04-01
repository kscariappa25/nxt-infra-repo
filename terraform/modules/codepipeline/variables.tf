variable "region" {
  description = "AWS services region"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "project_name" {
  description = "Name of the CodePipeline project"
  type        = string
}

variable "source_repo" {
  description = "Source repository URL"
  type        = string
}

variable "artifacts_bucket" {
  description = "S3 bucket for storing artifacts"
  type        = string
}

variable "codepipeline_role_arn" {
  description = "AWS CodePipeline Role ARN"
  type        = string
}

variable "codepipeline_tags" {
  description = "CodePipeline tags"
  type        = map(string)
}

variable "codebuild_project_name" {
  description = "Name of the CodeBuild project"
  type        = string
}

variable "codecommit_branch_name" {
  description = "CodeCommit branch name"
  type        = string
  default     = "main"
}

variable "codepipeline_owner" {
  description = "CodePipeline Owner"
  type        = string
  default     = "AWS"
}

variable "codepipeline_type" {
  description = "AWS CodePipeline Type"
  type        = string
}

variable "codepipeline_code_connection_arn" {
  description = "AWS CodePipeline Code Connection ARN"
  type        = string
}

variable "repo_parent_project_name" {
  description = "Repo Parent Project Name"
  type        = string
}
