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
  account_id     = data.aws_caller_identity.current.account_id
  region         = data.aws_region.current.name
  oidc_url       = replace(data.aws_eks_cluster.eks_cluster.identity[0].oidc[0].issuer, "https://", "")
  sqs_queue_name = "${var.cluster_name}-karpenter-interruption-queue"
}

resource "aws_sqs_queue" "karpenter_interruption_queue" {
  name                      = local.sqs_queue_name
  delay_seconds             = 90
  max_message_size          = 2048
  message_retention_seconds = 86400
  receive_wait_time_seconds = 10
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : { "AWS" : "*" },
        "Action" : "sqs:SendMessage",
        "Resource" : "arn:aws:sqs:${local.region}:${local.account_id}:${local.sqs_queue_name}",
        "Condition" : {
          "ArnEquals" : {
            "aws:SourceArn" : "arn:aws:ec2:${local.region}:${local.account_id}:instance/*"
          }
        }
      }
    ]
    }
  )
  tags = var.cluster_tags
}

module "karpenter_node_role" {
  source                       = "../../iam/roles_v2"
  role_name                    = "${var.cluster_name}-karpenter-node-role"
  assume_service               = ["ec2.amazonaws.com"]
  iam_service_role_policy_arns = var.karpenter_node_role_policies_arns
}

resource "aws_iam_instance_profile" "test_profile" {
  name = "KarpenterNodeInstanceProfile-${var.cluster_name}"
  role = module.karpenter_node_role.iam_role_name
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
        "Sid" : "AllowScopedEC2InstanceAccessActions",
        "Effect" : "Allow",
        "Resource" : [
          "arn:aws:ec2:${local.region}::image/*",
          "arn:aws:ec2:${local.region}::snapshot/*",
          "arn:aws:ec2:${local.region}:*:security-group/*",
          "arn:aws:ec2:${local.region}:*:subnet/*"
        ],
        "Action" : ["ec2:RunInstances", "ec2:CreateFleet"]
      },
      {
        "Sid" : "AllowScopedEC2LaunchTemplateAccessActions",
        "Effect" : "Allow",
        "Resource" : "arn:aws:ec2:${local.region}:*:launch-template/*",
        "Action" : ["ec2:RunInstances", "ec2:CreateFleet"],
        "Condition" : {
          "StringEquals" : { "aws:ResourceTag/kubernetes.io/cluster/${var.cluster_name}" : "owned" },
          "StringLike" : { "aws:ResourceTag/karpenter.sh/nodepool" : "*" }
        }
      },
      {
        "Sid" : "AllowRegionalReadActions",
        "Effect" : "Allow",
        "Resource" : "*",
        "Action" : [
          "ec2:DescribeImages",
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceTypeOfferings",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeLaunchTemplates",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSpotPriceHistory",
          "ec2:DescribeSubnets"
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
        "Sid" : "AllowPassingInstanceRole",
        "Effect" : "Allow",
        "Resource" : "${module.karpenter_node_role.iam_role_arn}",
        "Action" : "iam:PassRole",
        "Condition" : { "StringEquals" : { "iam:PassedToService" : ["ec2.amazonaws.com"] } }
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
    labels = {
      "app.kubernetes.io/managed-by" = "Helm"
      "app.kubernetes.io/instance"   = "karpenter"
      "app.kubernetes.io/name"       = "karpenter"
      "app.kubernetes.io/version"    = "1.1.1"
      "helm.sh/chart"                = "karpenter-1.1.1"
    }
    annotations = {
      "meta.helm.sh/release-name"      = "karpenter"
      "meta.helm.sh/release-namespace" = "karpenter"
      "eks.amazonaws.com/role-arn"     = aws_iam_role.karpenter_controller_role.arn
    }
  }
  automount_service_account_token = true
  depends_on                      = [kubernetes_namespace.karpenter_namespace]
}

module "karpenter_iam_fargate_pods_execution_role" {
  source         = "../../iam/roles_v2"
  role_name      = "${var.cluster_name}-karpenter-fargate-pods-execution-role"
  assume_service = ["eks-fargate-pods.amazonaws.com"]
  iam_service_role_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy",
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]
}

resource "aws_eks_fargate_profile" "karpenter_nodes_fargate_profile" {
  cluster_name           = var.cluster_name
  fargate_profile_name   = "karpenter-fargate-profile"
  pod_execution_role_arn = module.karpenter_iam_fargate_pods_execution_role.iam_role_arn
  subnet_ids             = var.cluster_subnet_ids

  selector {
    namespace = "karpenter"
  }
  tags = var.cluster_tags
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.eks_cluster.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.eks_cluster_auth.token
  }
}

resource "kubernetes_namespace" "karpenter_namespace" {
  metadata {
    name = "karpenter"
  }
}
