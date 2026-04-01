data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_eks_cluster" "eks_cluster" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "eks_cluster_auth" {
  name = var.cluster_name
}

provider "kubernetes" {
  host                   = var.cluster_endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks_cluster_auth.token
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name
  oidc_url   = replace(var.cluster_openid_connect_provider_url, "https://", "")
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

resource "aws_iam_role" "service_account_role" {
  name               = var.service_account_role_name
  assume_role_policy = data.aws_iam_policy_document.irsa.json
}

resource "aws_iam_policy" "external_secrets_policy" {
  name = "${var.service_account_role_name}-external-secrets-policy"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ],
        "Resource" : "arn:aws:secretsmanager:${local.region}:${local.account_id}:secret:*"
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "service_account_role_iam_policy_attachment" {
  policy_arn = aws_iam_policy.external_secrets_policy.arn
  role       = aws_iam_role.service_account_role.name
}

resource "kubernetes_service_account" "eks_service_account" {
  metadata {
    name      = var.service_account_name
    namespace = var.service_account_namespace
    annotations = {
      "eks.amazonaws.com/role-arn"     = aws_iam_role.service_account_role.arn
      "meta.helm.sh/release-name"      = var.service_account_helm_release_name
      "meta.helm.sh/release-namespace" = var.service_account_helm_release_namespace
    }
    labels = {
      "app.kubernetes.io/name"       = var.service_account_helm_release_name
      "app.kubernetes.io/managed-by" = "Helm"
    }
  }
  automount_service_account_token = true
}
