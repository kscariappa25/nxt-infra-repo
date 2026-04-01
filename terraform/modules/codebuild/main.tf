locals {
  codebuild_instance_type               = "BUILD_GENERAL1_SMALL"
  codebuild_instance_image              = "aws/codebuild/standard:7.0"
  codebuild_container_type              = "LINUX_CONTAINER"
  codebuild_image_pull_credentials_type = "CODEBUILD"
  codebuild_logs_location               = "${var.codebuild_artifacts_bucket_name}/build-logs"
}

resource "aws_codebuild_project" "codebuild_app_project" {
  name          = var.codebuild_project_name
  description   = var.codebuild_project_description
  build_timeout = 5
  service_role  = var.codebuild_role_arn

  artifacts {
    type     = "S3"
    location = var.codebuild_artifacts_bucket_name
  }

  cache {
    type     = "S3"
    location = var.codebuild_artifacts_bucket_name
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
      group_name  = "log-group"
      stream_name = "log-stream"
    }

    s3_logs {
      status   = "ENABLED"
      location = local.codebuild_logs_location
    }
  }

  source {
    type            = "BITBUCKET"
    location        = var.source_code_repo
    buildspec       = var.codebuild_buildspec_file_path
    git_clone_depth = 1

    auth {
      type     = "CODECONNECTIONS"
      resource = var.source_codeconnections_arn
    }

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = var.source_repo_branch
  tags           = var.codebuild_project_tags
}

resource "aws_codebuild_webhook" "codebuild_app_project" {
  project_name = aws_codebuild_project.codebuild_app_project.name
  build_type   = "BUILD"
  filter_group {
    filter {
      type    = "EVENT"
      pattern = "PULL_REQUEST_MERGED"
    }
    filter {
      type    = "BASE_REF"
      pattern = "main"
    }
  }
}
