data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_eks_cluster" "eks_cluster" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "eks_cluster_auth" {
  name = var.cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks_cluster_auth.token
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name
  oidc_url   = replace(data.aws_eks_cluster.eks_cluster.identity[0].oidc[0].issuer, "https://", "")
}

resource "aws_sqs_queue" "karpenter_interruption_queue" {
  name                      = "${var.cluster_name}-karpenter-interruption-queue"
  delay_seconds             = 90
  max_message_size          = 2048
  message_retention_seconds = 86400
  receive_wait_time_seconds = 10
  tags                      = var.cluster_tags
}

data "aws_iam_policy_document" "irsa" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      identifiers = ["arn:aws:iam::${local.account_id}:oidc-provider/${local.oidc_url}"]
      type        = "Federated"
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_url}:sub"
      values   = ["system:serviceaccount:${var.service_account_namespace}:${var.service_account_name}"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
    effect = "Allow"
  }
}

resource "aws_iam_role" "karpenter_controller_role" {
  name               = var.karpenter_controller_role_name
  assume_role_policy = data.aws_iam_policy_document.irsa.json
}

resource "aws_iam_policy" "karpenter_controller_role_iam_policy" {
  name       = "${var.cluster_name}-fargate-karpenter-controller-policy"
  depends_on = [aws_iam_role.karpenter_controller_role]
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowRegionalReadActions",
        "Effect" : "Allow",
        "Resource" : "*",
        "Action" : [
          "ec2:DescribeImages", "ec2:DescribeInstances",
          "ec2:DescribeInstanceTypeOfferings", "ec2:DescribeInstanceTypes",
          "ec2:DescribeLaunchTemplates", "ec2:DescribeSecurityGroups",
          "ec2:DescribeSpotPriceHistory", "ec2:DescribeSubnets"
        ],
        "Condition" : { "StringEquals" : { "aws:RequestedRegion" : "${local.region}" } }
      },
      {
        "Sid" : "AllowSSMReadActions",
        "Effect" : "Allow",
        "Resource" : "arn:aws:ssm:${local.region}::parameter/aws/service/*",
        "Action" : "ssm:GetParameter"
      },
      {
        "Sid" : "AllowPricingReadActions",
        "Effect" : "Allow",
        "Resource" : "*",
        "Action" : "pricing:GetProducts"
      },
      {
        "Sid" : "AllowInterruptionQueueActions",
        "Effect" : "Allow",
        "Resource" : "${aws_sqs_queue.karpenter_interruption_queue.arn}",
        "Action" : ["sqs:DeleteMessage", "sqs:GetQueueUrl", "sqs:ReceiveMessage"]
      },
      {
        "Sid" : "AllowAPIServerEndpointDiscovery",
        "Effect" : "Allow",
        "Resource" : "arn:aws:eks:${local.region}:${local.account_id}:cluster/${var.cluster_name}",
        "Action" : "eks:DescribeCluster"
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "karpenter_controller_role_iam_policy_attachment" {
  policy_arn = aws_iam_policy.karpenter_controller_role_iam_policy.arn
  role       = var.karpenter_controller_role_name
}

resource "kubernetes_service_account" "eks_service_account" {
  metadata {
    name      = var.service_account_name
    namespace = var.service_account_namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.karpenter_controller_role.arn
    }
  }
  automount_service_account_token = true
}
