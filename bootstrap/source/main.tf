locals {
  codebuild_instance_type               = "BUILD_GENERAL1_SMALL"
  codebuild_instance_image              = "aws/codebuild/standard:7.0"
  codebuild_container_type              = "LINUX_CONTAINER"
  codebuild_image_pull_credentials_type = "CODEBUILD"
  corebuild_cache_location              = "${var.codebuild_artifacts_bucket_name}/codebuild/${var.codebuild_project_name}"
  corebuild_logs_location               = "${var.codebuild_artifacts_bucket_name}/build-log"

  pipeline_tags = {
    environment = var.environment
    application = var.codebuild_project_name
  }
}

data "aws_codecommit_repository" "codecommit_infa_repo" {
  repository_name = var.repo_name
}

resource "aws_codebuild_project" "codebuild_app_project" {
  name          = "${var.codebuild_project_name}-build"
  description   = "Application CodeBuild Project"
  build_timeout = 5
  service_role  = aws_iam_role.codebuild_role.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  cache {
    type     = "S3"
    location = local.corebuild_cache_location
  }

  environment {
    compute_type                = local.codebuild_instance_type
    image                       = local.codebuild_instance_image
    type                        = local.codebuild_container_type
    image_pull_credentials_type = local.codebuild_image_pull_credentials_type

    dynamic "environment_variable" {
      for_each = var.codebuild_environment_variables
      content {
        name  = environment_variable.key
        value = environment_variable.value
      }
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "${var.codebuild_project_name}-log-group"
      stream_name = "${var.codebuild_project_name}-log-stream"
    }

    s3_logs {
      status   = "ENABLED"
      location = local.corebuild_logs_location
    }
  }

  source {
    type            = "CODECOMMIT"
    location        = data.aws_codecommit_repository.codecommit_infa_repo.clone_url_http
    buildspec       = var.codebuild_buildspec_file_path
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = "master"
  tags           = local.pipeline_tags
}

resource "aws_codepipeline" "ngem_ops_app_codepipeline" {
  name          = "${var.codebuild_project_name}-pipeline"
  role_arn      = aws_iam_role.codebuild_role.arn
  pipeline_type = var.codepipeline_type

  artifact_store {
    type     = "S3"
    location = var.artifacts_bucket
  }

  stage {
    name = "Source"

    action {
      name             = "${var.codebuild_project_name}-codepipeline-source-stage"
      category         = "Source"
      owner            = var.codepipeline_owner
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["${var.codebuild_project_name}-stage-artifact"]
      configuration = {
        RepositoryName       = data.aws_codecommit_repository.codecommit_infa_repo.repository_name
        BranchName           = "master"
        PollForSourceChanges = true
      }
    }
  }

  stage {
    name = "Build"

    action {
      name             = aws_codebuild_project.codebuild_app_project.name
      category         = "Build"
      owner            = var.codepipeline_owner
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["${var.codebuild_project_name}-stage-artifact"]
      output_artifacts = ["${var.codebuild_project_name}-codepipeline-build-output"]
      configuration = {
        ProjectName = aws_codebuild_project.codebuild_app_project.name
      }
    }
  }
  tags = local.pipeline_tags
}
