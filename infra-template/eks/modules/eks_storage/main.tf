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
  account_id = data.aws_caller_identity.current.account_id
  oidc_url   = replace(data.aws_eks_cluster.eks_cluster.identity[0].oidc[0].issuer, "https://", "")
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
      values   = ["system:serviceaccount:${var.ebs_csi_service_account_namespace}:${var.ebs_csi_service_account_name}"]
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
  name               = var.ebs_csi_service_account_role_name
  assume_role_policy = data.aws_iam_policy_document.irsa.json
}

resource "aws_iam_role_policy_attachment" "service_account_role_iam_policy_attachment" {
  for_each   = toset(var.ebs_csi_service_account_role_iam_policies)
  policy_arn = each.key
  role       = aws_iam_role.service_account_role.name
}

resource "aws_iam_policy" "cluster_ebs_csi_extended_permissions_policy" {
  name = "${var.cluster_name}-ebs-csi-extended-permissions-policy"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : ["ec2:CreateVolume"],
        "Resource" : "*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "kms:Decrypt",
          "kms:GenerateDataKeyWithoutPlaintext",
          "kms:CreateGrant"
        ],
        "Resource" : "*"
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "ebs_csi_role_policy_attachment" {
  policy_arn = aws_iam_policy.cluster_ebs_csi_extended_permissions_policy.arn
  role       = aws_iam_role.service_account_role.name
}

resource "kubernetes_service_account" "ebs_csi_service_account" {
  metadata {
    name      = var.ebs_csi_service_account_name
    namespace = var.ebs_csi_service_account_namespace
    annotations = {
      "eks.amazonaws.com/role-arn"     = aws_iam_role.service_account_role.arn
      "meta.helm.sh/release-name"      = "aws-ebs-csi-driver"
      "meta.helm.sh/release-namespace" = "kube-system"
    }
    labels = {
      "app.kubernetes.io/name"       = "aws-ebs-csi-driver"
      "app.kubernetes.io/managed-by" = "Helm"
    }
  }
  automount_service_account_token = true
}

resource "kubernetes_storage_class" "cluster_storage_class" {
  metadata {
    name = var.ebs_storage_class_name
    annotations = {
      "meta.helm.sh/release-name"                   = "aws-ebs-csi-driver"
      "meta.helm.sh/release-namespace"              = "kube-system"
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
    labels = {
      "app.kubernetes.io/managed-by" = "Helm"
    }
  }

  storage_provisioner = "ebs.csi.aws.com"
  reclaim_policy      = "Retain"
  parameters = {
    "encrypted" = "true"
    "type"      = "gp3"
  }
  allow_volume_expansion = true
  volume_binding_mode    = "WaitForFirstConsumer"
  allowed_topologies {
    match_label_expressions {
      key    = "topology.ebs.csi.aws.com/zone"
      values = var.storage_class_availability_zones
    }
  }
}
