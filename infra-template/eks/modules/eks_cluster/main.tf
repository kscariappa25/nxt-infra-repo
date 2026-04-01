module "cluster_iam_cluster_role" {
  source = "../iam/roles"

  role_name                   = "${var.cluster_name}-cluster-role"
  assume_service              = ["eks.amazonaws.com", "ec2.amazonaws.com"]
  iam_service_role_policy_arn = "arn:aws:iam::aws:policy/${var.cluster_service_role_iam_policy_name}"
}

module "cluster_iam_role" {
  source = "../iam/roles"

  role_name                   = "${var.cluster_name}-role"
  assume_service              = ["eks.amazonaws.com"]
  iam_service_role_policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

module "cluster_iam_service_role" {
  source = "../iam/roles"

  role_name                   = "${var.cluster_name}-service-role"
  assume_service              = ["eks.amazonaws.com"]
  iam_service_role_policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
}

resource "aws_iam_policy" "cluster_service_role_iam_policy" {
  name = "${var.cluster_name}-service-role-policy"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : ["iam:CreateServiceLinkedRole"],
        "Resource" : "*",
        "Condition" : {
          "StringEquals" : {
            "iam:AWSServiceName" : "elasticloadbalancing.amazonaws.com"
          }
        }
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "ec2:DescribeAccountAttributes",
          "ec2:DescribeAddresses",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeVpcs",
          "ec2:DescribeVpcPeeringConnections",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeInstances",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DescribeTags",
          "ec2:GetCoipPoolUsage",
          "ec2:DescribeCoipPools",
          "ec2:DescribeRouteTables",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeLoadBalancerAttributes",
          "elasticloadbalancing:DescribeListeners",
          "elasticloadbalancing:DescribeListenerCertificates",
          "elasticloadbalancing:DescribeSSLPolicies",
          "elasticloadbalancing:DescribeRules",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetGroupAttributes",
          "elasticloadbalancing:DescribeTargetHealth",
          "elasticloadbalancing:DescribeTags"
        ],
        "Resource" : "*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "cognito-idp:DescribeUserPoolClient",
          "acm:ListCertificates",
          "acm:DescribeCertificate",
          "iam:ListServerCertificates",
          "iam:GetServerCertificate",
          "iam:CreateServiceLinkedRole",
          "waf-regional:GetWebACL",
          "waf-regional:GetWebACLForResource",
          "waf-regional:AssociateWebACL",
          "waf-regional:DisassociateWebACL",
          "wafv2:GetWebACL",
          "wafv2:GetWebACLForResource",
          "wafv2:AssociateWebACL",
          "wafv2:DisassociateWebACL",
          "shield:GetSubscriptionState",
          "shield:DescribeProtection",
          "shield:CreateProtection",
          "shield:DeleteProtection"
        ],
        "Resource" : "*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:CreateSecurityGroup",
          "ec2:CreateTags",
          "ec2:DeleteTags",
          "ec2:DeleteSecurityGroup",
          "elasticloadbalancing:CreateLoadBalancer",
          "elasticloadbalancing:CreateTargetGroup",
          "elasticloadbalancing:CreateListener",
          "elasticloadbalancing:DeleteListener",
          "elasticloadbalancing:CreateRule",
          "elasticloadbalancing:DeleteRule",
          "elasticloadbalancing:AddTags",
          "elasticloadbalancing:RemoveTags",
          "elasticloadbalancing:ModifyLoadBalancerAttributes",
          "elasticloadbalancing:SetIpAddressType",
          "elasticloadbalancing:SetSecurityGroups",
          "elasticloadbalancing:SetSubnets",
          "elasticloadbalancing:DeleteLoadBalancer",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyTargetGroupAttributes",
          "elasticloadbalancing:DeleteTargetGroup",
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets",
          "elasticloadbalancing:SetWebAcl",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:AddListenerCertificates",
          "elasticloadbalancing:RemoveListenerCertificates",
          "elasticloadbalancing:ModifyRule",
          "elasticloadbalancing:ConfigureHealthCheck"
        ],
        "Resource" : "*"
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "iam_service_role_inline_policy_attachment" {
  policy_arn = aws_iam_policy.cluster_service_role_iam_policy.arn
  role       = module.cluster_iam_service_role.iam_role_name
  depends_on = [
    module.cluster_iam_service_role,
    aws_iam_policy.cluster_service_role_iam_policy
  ]
}

resource "aws_eks_cluster" "ngem_ops_eks_cluster" {
  name                          = var.cluster_name
  tags                          = var.cluster_tags
  role_arn                      = module.cluster_iam_service_role.iam_role_arn
  version                       = var.cluster_kubernetes_version
  enabled_cluster_log_types     = var.enabled_cluster_log_types
  bootstrap_self_managed_addons = var.bootstrap_self_managed_addons_enabled

  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  lifecycle {
    create_before_destroy = true
  }

  vpc_config {
    security_group_ids      = [aws_security_group.ngem_ops_cluster_sg.id]
    subnet_ids              = data.aws_subnets.ngem_ops_cluster_private_subnets.ids
    endpoint_private_access = var.cluster_endpoint_private_access
    endpoint_public_access  = var.cluster_endpoint_public_access
  }

  depends_on = [
    module.cluster_iam_service_role.iam_service_role,
    module.cluster_iam_cluster_role,
    aws_security_group.ngem_ops_cluster_sg
  ]
}

data "aws_vpc" "ngem_ops_cluster_vpc" {
  filter {
    name   = "tag:Name"
    values = ["main"]
  }
}

resource "aws_security_group" "ngem_ops_cluster_sg" {
  name        = "${var.cluster_name}-sg"
  description = "Allow TLS inbound and outbound traffic"
  vpc_id      = data.aws_vpc.ngem_ops_cluster_vpc.id
}

data "aws_subnets" "ngem_ops_cluster_private_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.ngem_ops_cluster_vpc.id]
  }

  filter {
    name   = "tag:${var.private_subnet_tag_key_name}"
    values = ["${var.private_subnet_tag_value_name}"]
  }

  tags = {
    Name = "main-private-*"
  }
}

data "aws_subnets" "ngem_ops_cluster_public_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.ngem_ops_cluster_vpc.id]
  }

  filter {
    name   = "tag:${var.public_subnet_tag_key_name}"
    values = ["${var.public_subnet_tag_value_name}"]
  }

  tags = {
    Name = "main-public-*"
  }
}

resource "aws_ec2_tag" "update_tags_on_subnet" {
  for_each    = toset(data.aws_subnets.ngem_ops_cluster_private_subnets.ids)
  resource_id = each.value
  key         = "kubernetes.io/role/internal-elb"
  value       = "1"
}

resource "aws_ec2_tag" "update_tags_on_public_subnet" {
  for_each    = toset(data.aws_subnets.ngem_ops_cluster_public_subnets.ids)
  resource_id = each.value
  key         = "kubernetes.io/role/elb"
  value       = "1"
}
