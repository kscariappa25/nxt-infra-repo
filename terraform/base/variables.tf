variable "codebuild_role_name" {
  type        = string
  description = "AWS pipeline role name"
  default     = "ngem-ops-codebuild-manager-role"
}

variable "codepipeline_role_name" {
  type        = string
  description = "AWS pipeline role ARN"
  default     = "ngem-ops-codepipeline-manager-role"
}

variable "artifacts_bucket_name" {
  description = "AWS S3 artifacts bucket name"
  type        = string
  default     = "ngem-ops-artifacts"
}

variable "infra_backend_bucket_name" {
  description = "AWS S3 infra backend bucket name"
  type        = string
  default     = "ngem-ops-infra"
}

variable "dynamodb_table_name" {
  description = "AWS DynamoDB table name"
  type        = string
  default     = "ngem-ops-infra-remote-state"
}

variable "eks_cluster_name" {
  type        = string
  description = "Cluster Name"
  default     = "ngem-ops-dev-cluster"
}

variable "codeartifact_domain_name" {
  type        = string
  description = "CodeArtifact domain name"
  default     = "ngem-ops"
}

variable "codeartifact_python_repository_name" {
  type        = string
  description = "CodeArtifact python repository name"
  default     = "ngem-ops-python"
}

variable "codeartifact_token_refresh_lambda_name" {
  type        = string
  description = "CodeArtifact Token Refresh Lambda Name"
  default     = "ngem-ops-codeartifact-token-refresh-function"
}

variable "codeartifact_token_refresh_lambda_role_name" {
  type        = string
  description = "CodeArtifact token refresh lambda IAM role name"
  default     = "ngem-ops-codepipeline-manager-role"
}

variable "codeartifact_token_refresh_lambda_repo_name" {
  type        = string
  description = "CodeArtifact Token Refresh Lambda ECR image repository name"
  default     = "devops/code-artifact-token-manager"
}

variable "codeartifact_token_refresh_lambda_image_tag" {
  type        = string
  description = "CodeArtifact Token Refresh Lambda ECR image repository tag"
  default     = "latest"
}

variable "lambda_timeout" {
  type        = string
  description = "CodeArtifact Token Refresh Lambda timeout"
  default     = "300"
}

variable "notification_queue_name" {
  type        = string
  description = "Notifications SQS queue name."
  default     = "ngem-ops-notification-queue"
}
