variable "project_name" {
  type        = string
  description = "AWS CodeBuild and code pipeline project name"
}

variable "codebuild_iam_role_name" {
  description = "CodeBuild IAM Role name"
  type        = string
  default     = "ngem-ops-codebuild-manager-role"
}

variable "codepipeline_iam_role_name" {
  description = "CodePipeline IAM Role name"
  type        = string
  default     = "ngem-ops-codepipeline-manager-role"
}

variable "codebuild_buildspec_file_path" {
  description = "AWS CodeBuild build spec file path"
  type        = string
  default     = "./buildspec.yml"
}

variable "codecommit_app_repo_default_branch" {
  description = "AWS CodeCommit App repo default branch"
  type        = string
  default     = "main"
}

variable "codecommit_infra_repo_default_branch" {
  description = "AWS CodeCommit Infra repo default branch"
  type        = string
  default     = "main"
}

variable "codepipeline_type" {
  description = "AWS CodePipeline Type"
  type        = string
  default     = "V2"
}

variable "ecr_mutability_status" {
  description = "AWS ECR repository mutability status"
  type        = string
  default     = "MUTABLE"
}

variable "eks_cluster_name" {
  type        = string
  description = "Cluster Name"
  default     = "ngem-ops-dev-cluster"
}

variable "service_account_namespace" {
  type        = string
  description = "Service account namespace"
  default     = "default"
}

variable "repo_parent_project_name" {
  description = "Repo Parent Project Name"
  type        = string
  default     = "nextgenhealthcareinc"
}
