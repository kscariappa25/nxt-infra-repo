variable "repo_name" {
  type    = string
  default = "ngem-infra-core"
}

variable "default_branch" {
  type    = string
  default = "main"
}

variable "environment" {
  type = string
}

variable "codebuild_project_name" {
  type = string
}

variable "codebuild_environment_variables" {
  type = map(string)
  default = {
    "TERRAFORM_ACTION"             = "apply"
    "DESTINATION_ACCOUNT_id"       = ""
    "DESTINATION_ACCOUNT_ROLE_NAME" = ""
    "DESTINATION_PROJECT_NAME"     = ""
  }
}

variable "codebuild_buildspec_file_path" {
  type    = string
  default = "./buildspec_cross_account_dev.yml"
}

variable "codebuild_artifacts_bucket_name" {
  type    = string
  default = "ngem-ops-artifacts"
}

variable "codepipeline_type" {
  type    = string
  default = "V2"
}

variable "artifacts_bucket" {
  type    = string
  default = "ngem-ops-artifacts"
}

variable "codepipeline_owner" {
  type    = string
  default = "AWS"
}
