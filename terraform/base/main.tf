data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

locals {
  account_id                                  = data.aws_caller_identity.current.account_id
  region                                      = data.aws_region.current.name
  codepipeline_access_policy_arn              = "arn:aws:iam::aws:policy/AWSCodePipeline_FullAccess"
  codebuild_access_policy_arn                 = "arn:aws:iam::aws:policy/AWSCodeBuildAdminAccess"
  eks_access_policy_arn                       = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"
  codeartifact_token_refresh_lambda_role_arn  = "arn:aws:iam::${local.account_id}:role/${var.codeartifact_token_refresh_lambda_role_name}"
  codeartifact_token_refresh_lambda_image_uri = "${local.account_id}.dkr.ecr.${local.region}.amazonaws.com/${var.codeartifact_token_refresh_lambda_repo_name}:${var.codeartifact_token_refresh_lambda_image_tag}"
  codebuild_terraform_backend_params = {
    "ARTIFACTS_BUCKET" : var.artifacts_bucket_name,
    "BACKEND_BUCKET" : var.infra_backend_bucket_name,
    "DYNAMODB_TABLE" : var.dynamodb_table_name,
    "EKS_CLUSTER_NAME" : var.eks_cluster_name
  }
  project_tags = {
    application : "ngem-ops"
  }
}

module "artifacts_bucket" {
  source      = "../modules/s3"
  bucket_name = var.artifacts_bucket_name
  region      = local.region
  bucket_tags = local.project_tags
}

resource "aws_ssm_parameter" "app_params" {
  for_each = local.codebuild_terraform_backend_params
  name     = each.key
  type     = "SecureString"
  value    = each.value
}

resource "aws_iam_policy" "codebuild_extended_permissions_iam_policy" {
  name        = "codebuild-extended-permissions-iam-policy"
  path        = "/"
  description = "IAM policy to add extra identified permission to codebuild"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Action" : ["codecommit:*"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:codecommit:${local.region}:${local.account_id}:*"]
      },
      {
        "Action" : ["logs:CreateLogStream", "s3:*", "codestar-connections:*"],
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : ["ecr:*"],
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        "Effect" : "Allow",
        "Resource" : [
          "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/codebuild/*",
          "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/codebuild/*:*"
        ]
      },
      {
        "Action" : ["codecommit:GitPull"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:codecommit:${local.region}:${local.account_id}:*"]
      },
      {
        "Action" : ["codebuild:*"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:codebuild:${local.region}:${local.account_id}:report-group/*"]
      },
      {
        "Action" : ["dynamodb:*"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:dynamodb:${local.region}:${local.account_id}:table/*"]
      },
      {
        "Action" : ["ssm:GetParameters"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:ssm:${local.region}:${local.account_id}:parameter/*"]
      },
      {
        "Action" : ["sns:*"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:sns:${local.region}:${local.account_id}:*"]
      },
      {
        "Action" : "sts:AssumeRole",
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : "eks:DescribeCluster",
        "Effect" : "Allow",
        "Resource" : "arn:aws:eks:${local.region}:${local.account_id}:cluster/*"
      },
      {
        "Action" : [
          "codepipeline:GetPipeline", "codepipeline:ListTagsForResource",
          "codepipeline:CreatePipeline", "codepipeline:DeletePipeline",
          "codepipeline:TagResource", "codepipeline:UpdatePipeline"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "arn:aws:codepipeline:${local.region}:${local.account_id}:*",
          "arn:aws:codepipeline:${local.region}:${local.account_id}:*/*"
        ]
      },
      {
        "Action" : ["secretsmanager:GetSecretValue", "secretsmanager:PutSecretValue"],
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : [
          "iam:GetRole", "iam:PassRole", "iam:DeleteRole", "iam:CreateRole",
          "iam:TagRole", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies",
          "iam:ListInstanceProfilesForRole", "iam:AttachRolePolicy", "iam:CreatePolicy"
        ],
        "Effect" : "Allow",
        "Resource" : "arn:aws:iam::${local.account_id}:role/*"
      },
      {
        "Action" : [
          "iam:CreatePolicy", "iam:GetPolicy", "iam:GetPolicyVersion",
          "iam:ListRolePolicies", "iam:ListAttachedRolePolicies",
          "iam:AttachRolePolicy", "iam:ListPolicyVersions", "iam:DeletePolicy"
        ],
        "Effect" : "Allow",
        "Resource" : "arn:aws:iam::${local.account_id}:policy/*"
      },
      {
        "Action" : ["events:ListTagsForResource"],
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : ["ssm:GetParameter", "ssm:DescribeParameters", "ssm:ListTagsForResource", "ssm:DeleteParameter"],
        "Effect" : "Allow",
        "Resource" : "*"
      }
    ]
    }
  )
}

module "codebuild_iam_role" {
  source                      = "../modules/iam"
  role_name                   = var.codebuild_role_name
  assume_services             = ["codebuild.amazonaws.com", "codepipeline.amazonaws.com", "lambda.amazonaws.com"]
  iam_service_role_policy_arn = local.codebuild_access_policy_arn
}

resource "aws_iam_policy_attachment" "codebuild_extended_iam_policy_attachment" {
  name       = "codebuild-extended-iam-policy-attachment"
  roles      = [var.codebuild_role_name]
  policy_arn = aws_iam_policy.codebuild_extended_permissions_iam_policy.arn
}

resource "aws_iam_policy" "codepipeline_extended_permissions_iam_policy" {
  name        = "codepipeline-extended-permissions-iam-policy"
  path        = "/"
  description = "IAM policy to add extra identified permission to codepipeline"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" : "Allow",
        "Action" : [
          "codecommit:GetBranch", "codecommit:GetCommit",
          "codecommit:UploadArchive", "codecommit:GetUploadArchiveStatus",
          "codecommit:CancelUploadArchive"
        ],
        "Resource" : ["arn:aws:codecommit:${local.region}:${local.account_id}:*"]
      },
      { "Effect" : "Allow", "Action" : ["iam:PassRole"], "Resource" : "*" },
      { "Effect" : "Allow", "Action" : ["s3:*"], "Resource" : "*" },
      {
        "Effect" : "Allow",
        "Action" : ["ecr:DescribeImages"],
        "Resource" : "arn:aws:ecr:${local.region}:${local.account_id}:repository/*"
      },
      {
        "Effect" : "Allow",
        "Action" : ["codebuild:StartBuild", "codebuild:BatchGetBuilds"],
        "Resource" : [
          "arn:aws:codebuild:${local.region}:${local.account_id}:project/*",
          "arn:aws:codebuild:${local.region}:${local.account_id}:build/*"
        ]
      },
      {
        "Effect" : "Allow",
        "Action" : ["secretsmanager:GetSecretValue", "secretsmanager:PutSecretValue"],
        "Resource" : "*"
      },
      { "Effect" : "Allow", "Action" : "sts:AssumeRole", "Resource" : "*" },
      { "Effect" : "Allow", "Action" : "kms:Decrypt", "Resource" : "*" },
      { "Effect" : "Allow", "Action" : "ssm:GetParameter", "Resource" : "*" },
      {
        "Effect" : "Allow",
        "Resource" : "*",
        "Action" : ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
      },
      {
        "Action" : ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"],
        "Effect" : "Allow",
        "Resource" : "*"
      }
    ]
    }
  )
}

module "codepipeline_iam_role" {
  source                      = "../modules/iam"
  role_name                   = var.codepipeline_role_name
  assume_services             = ["codepipeline.amazonaws.com", "codebuild.amazonaws.com", "lambda.amazonaws.com"]
  iam_service_role_policy_arn = local.codepipeline_access_policy_arn
}

resource "aws_iam_policy_attachment" "codepipeline_extended_iam_policy_attachment" {
  name       = "codepipeline-extended-iam-policy-attachment"
  roles      = [var.codepipeline_role_name]
  policy_arn = aws_iam_policy.codepipeline_extended_permissions_iam_policy.arn
}

resource "aws_eks_access_entry" "eks_access_entry" {
  cluster_name  = var.eks_cluster_name
  principal_arn = module.codebuild_iam_role.iam_role_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "eks_access_policy_association" {
  cluster_name  = var.eks_cluster_name
  policy_arn    = local.eks_access_policy_arn
  principal_arn = module.codebuild_iam_role.iam_role_arn

  access_scope {
    type = "cluster"
  }
}

module "ngem_ops_codeartifact_domain" {
  source                   = "../modules/codeartifact/domain"
  codeartifact_domain_name = var.codeartifact_domain_name
  codeartifact_domain_tags = local.project_tags
}

module "ngem_ops_codeartifact_python_repository" {
  source                       = "../modules/codeartifact/repository"
  codeartifact_repository_name = var.codeartifact_python_repository_name
  codeartifact_domain          = module.ngem_ops_codeartifact_domain.codeartifact_domain_url
}

module "ngem_ops_codeartifact_token_refresh_lambda" {
  source                    = "../modules/lambda"
  lambda_function_name      = var.codeartifact_token_refresh_lambda_name
  lambda_execution_role_arn = local.codeartifact_token_refresh_lambda_role_arn
  lambda_image_uri          = local.codeartifact_token_refresh_lambda_image_uri
  lambda_tags               = local.project_tags
  lambda_timeout            = var.lambda_timeout
}

resource "aws_iam_policy" "codeartifact_token_refresh_lambda_schedule_iam_policy" {
  name        = "codeartifact_token_refresh_lambda_schedule_iam_policy"
  path        = "/"
  description = "IAM policy to add codeartifact token_refresh lambda schedule permissions"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Action" : ["lambda:InvokeFunction"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:lambda:${local.region}:${local.account_id}:function:*"]
      }
    ]
    }
  )
}

module "codeartifact_token_refresh_lambda_schedule_iam_role" {
  source                      = "../modules/iam"
  role_name                   = "ngem-ops-codeartifact-token-refresh-lambda-schedule-role"
  assume_services             = ["scheduler.amazonaws.com"]
  iam_service_role_policy_arn = aws_iam_policy.codeartifact_token_refresh_lambda_schedule_iam_policy.arn
}

module "ngem_ops_codeartifact_token_refresh_lambda_schedule" {
  source                   = "../modules/eventbridge/lambda-invoke-scheduler"
  schedule_name            = "ngem-ops-code-artifact-token-refresh"
  target_lambda_arn        = module.ngem_ops_codeartifact_token_refresh_lambda.aws_lambda_arn
  schedule_target_role_arn = module.codeartifact_token_refresh_lambda_schedule_iam_role.iam_role_arn
  schedule_expression      = "rate(11 hours)"
}

resource "aws_iam_policy" "eventbridge_rule_sqs_iam_policy" {
  name        = "ngem-ops-eventbridge-rule-sqs-policy"
  path        = "/"
  description = "IAM policy to send event pipeline notifications to SQS queue."
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : ["sqs:SendMessage"],
        "Resource" : "arn:aws:sqs:${local.region}:${local.account_id}:*"
      }
    ]
    }
  )
}

module "eventbridge_rule_sqs_iam_policy" {
  source                      = "../modules/iam"
  role_name                   = "ngem-ops-eventbridge-rule-sqs-role"
  assume_services             = ["events.amazonaws.com"]
  iam_service_role_policy_arn = aws_iam_policy.eventbridge_rule_sqs_iam_policy.arn
}
