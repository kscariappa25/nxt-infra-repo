data "aws_caller_identity" "current" {}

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
  account_id                               = data.aws_caller_identity.current.account_id
  oidc_url                                 = replace(data.aws_eks_cluster.eks_cluster.identity[0].oidc[0].issuer, "https://", "")
  amp_service_account_namespace            = "monitoring"
  amp_service_account_name                 = "amp-iamproxy-ingest-service-account"
  amp_service_account_role_name            = "${var.cluster_name}-amp-iamproxy-ingest-role"
  amp_service_account_role_iam_policy_name = "${var.cluster_name}-amp-iamproxy-ingest-policy"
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
      values   = ["system:serviceaccount:${local.amp_service_account_namespace}:${local.amp_service_account_name}"]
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
  name               = local.amp_service_account_role_name
  assume_role_policy = data.aws_iam_policy_document.irsa.json
}

resource "aws_iam_policy" "cluster_amp_extended_permissions_policy" {
  name = local.amp_service_account_role_iam_policy_name
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "aps:RemoteWrite",
          "aps:GetSeries",
          "aps:GetLabels",
          "aps:GetMetricMetadata",
          "aps:QueryMetrics"
        ],
        "Resource" : "*"
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "service_account_role_iam_policy_attachment" {
  policy_arn = aws_iam_policy.cluster_amp_extended_permissions_policy.arn
  role       = aws_iam_role.service_account_role.name
}
