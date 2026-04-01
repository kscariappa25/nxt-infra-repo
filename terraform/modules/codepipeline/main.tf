resource "aws_codepipeline" "ngem_ops_app_codepipeline" {
  name          = var.project_name
  role_arn      = var.codepipeline_role_arn
  pipeline_type = var.codepipeline_type

  artifact_store {
    type     = "S3"
    location = var.artifacts_bucket
  }

  stage {
    name = "Source"

    action {
      name             = "${var.project_name}-codepipeline-source-stage"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["${var.project_name}-stage-artifact"]
      configuration = {
        ConnectionArn    = var.codepipeline_code_connection_arn
        FullRepositoryId = "nextgenhealthcareinc/${var.project_name}"
        BranchName       = "${var.codecommit_branch_name}"
      }
    }
  }

  stage {
    name = "Build"

    action {
      name             = "${var.project_name}-codepipeline-build-stage"
      category         = "Build"
      owner            = var.codepipeline_owner
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["${var.project_name}-stage-artifact"]
      output_artifacts = ["${var.project_name}-codepipeline-build-output"]
      configuration = {
        ProjectName = var.codebuild_project_name
      }
    }
  }

  tags = var.codepipeline_tags
}
