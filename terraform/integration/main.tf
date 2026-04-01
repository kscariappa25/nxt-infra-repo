data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_eks_cluster" "eks_cluster" {
  name = var.eks_cluster_name
}

data "aws_eks_cluster_auth" "eks_cluster_auth" {
  name = var.eks_cluster_name
}

data "aws_codestarconnections_connection" "bitbucket_codeconnection" {
  name = "bitbucket-cloud"
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks_cluster_auth.token
}

locals {
  account_id                 = data.aws_caller_identity.current.account_id
  region                     = data.aws_region.current.name
  codebuild_project_name     = "${var.project_name}-build"
  artifacts_bucket_name      = "${var.project_name}-artifacts"
  ecr_repo_name              = "${var.project_name}-container-repo"
  codecommit_app_repo_name   = "${var.project_name}-app-repo"
  codecommit_infra_repo_name = "${var.project_name}-infra-repo"
  project_tags               = { application : "ngem-ops" }
  codebuild_role_arn         = "arn:aws:iam::${local.account_id}:role/${var.codebuild_iam_role_name}"
  codepipeline_role_arn      = "arn:aws:iam::${local.account_id}:role/${var.codepipeline_iam_role_name}"
  codebuild_environment_variables = {
    "PROJECT_NAME" : "${var.project_name}"
  }
  project_identifier        = replace("${var.eks_cluster_name}-${var.project_name}", "_", "-")
  service_account_name      = "${var.project_name}-sa"
  service_account_role_name = "${local.project_identifier}-role"
  oidc_url                  = replace(data.aws_eks_cluster.eks_cluster.identity[0].oidc[0].issuer, "https://", "")
  service_account_namespace = var.service_account_namespace
  bitbucket_codeconnection_arn = data.aws_codestarconnections_connection.bitbucket_codeconnection.arn
  bitbucket_source_repo     = "https://bitbucket.org/${var.repo_parent_project_name}/${var.project_name}.git"
}

module "ngem_ops_ecr_app_repo" {
  source                = "../modules/ecr"
  ecr_repo_name         = local.ecr_repo_name
  ecr_mutability_status = var.ecr_mutability_status
  ecr_tags              = local.project_tags
}

module "ngem_ops_build_artifacts_bucket" {
  source      = "../modules/s3"
  bucket_name = local.artifacts_bucket_name
  region      = local.region
  bucket_tags = local.project_tags
}

module "codebuild_app_project" {
  source                          = "../modules/codebuild"
  aws_account_id                  = local.account_id
  region                          = local.region
  codebuild_project_name          = local.codebuild_project_name
  codebuild_role_arn              = local.codebuild_role_arn
  codebuild_artifacts_bucket_name = local.artifacts_bucket_name
  source_repo_branch              = var.codecommit_app_repo_default_branch
  codebuild_ecr_repositories      = [module.ngem_ops_ecr_app_repo.ecr_repo_arn]
  codebuild_project_tags          = local.project_tags
  source_code_repo                = local.bitbucket_source_repo
  codebuild_buildspec_file_path   = var.codebuild_buildspec_file_path
  ecr_repo_name                   = local.ecr_repo_name
  codebuild_environment_variables = local.codebuild_environment_variables
  source_codeconnections_arn      = local.bitbucket_codeconnection_arn
}

module "ngem_ops_app_codepipeline" {
  source                           = "../modules/codepipeline"
  region                           = local.region
  aws_account_id                   = local.account_id
  project_name                     = var.project_name
  codepipeline_type                = var.codepipeline_type
  codepipeline_role_arn            = local.codepipeline_role_arn
  artifacts_bucket                 = local.artifacts_bucket_name
  codecommit_branch_name           = var.codecommit_app_repo_default_branch
  source_repo                      = local.bitbucket_source_repo
  codebuild_project_name           = module.codebuild_app_project.codebuild_project_name
  codepipeline_tags                = local.project_tags
  codepipeline_code_connection_arn = local.bitbucket_codeconnection_arn
  repo_parent_project_name         = var.repo_parent_project_name
}

data "aws_iam_policy_document" "iam_role_trust_policy" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_url}:sub"
      values   = ["system:serviceaccount:${local.service_account_namespace}:${local.service_account_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    principals {
      identifiers = ["arn:aws:iam::${local.account_id}:oidc-provider/${local.oidc_url}"]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "irsa_role" {
  assume_role_policy = data.aws_iam_policy_document.iam_role_trust_policy.json
  name               = local.service_account_role_name
  tags               = local.project_tags
}

resource "kubernetes_service_account" "eks_service_account" {
  metadata {
    name      = local.service_account_name
    namespace = local.service_account_namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = "${aws_iam_role.irsa_role.arn}"
    }
  }
  automount_service_account_token = true
}
