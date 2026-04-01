resource "aws_iam_role" "cross_account_role" {
  name = "${var.destination_cross_account_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          AWS = "arn:aws:iam::${var.source_aws_accountid}:role/${var.source_aws_role_name}"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "cross_account_policy" {
  name        = "${var.destination_cross_account_name}-policy"
  description = "Policy to allow creating resource in cross account"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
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
          "shield:DeleteProtection",
          "dynamodb:*"
        ],
        "Resource" : "*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem",
          "dynamodb:Scan"
        ],
        "Resource" : "arn:aws:dynamodb:us-east-1:${var.source_aws_accountid}:table/${var.source_dynamodb_table_name}"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "eks:DescribeCluster",
          "eks:ListClusters",
          "eks:DescribeFargateProfiles"
        ],
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy_aws_managed" {
  role       = aws_iam_role.cross_account_role.name
  for_each   = toset(var.cross_account_role_iam_policies)
  policy_arn = each.key
}

resource "aws_iam_role_policy_attachment" "attach_policy_customer_managed" {
  role       = aws_iam_role.cross_account_role.name
  policy_arn = aws_iam_policy.cross_account_policy.arn
}

resource "aws_iam_instance_profile" "ec2_iam_instance_profile" {
  name = "ec2_iam_instance_profile"
  role = aws_iam_role.ec2_role_ssm.name
}

resource "aws_iam_role" "ec2_role_ssm" {
  name = "ngem-ops-service-access"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attaching_policy_aws_managed_ec2" {
  role       = aws_iam_role.ec2_role_ssm.name
  for_each   = toset(var.ec2_role_iam_policies)
  policy_arn = each.key
}

resource "aws_iam_policy" "ngem-ops-eks-policy" {
  name        = "ngem-ops-eks-cluster-policy"
  description = "Custom policy for EC2 instance"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Sid" : "VisualEditor1",
        "Effect" : "Allow",
        "Action" : [
          "eks:*",
          "iam:GetOpenIDConnectProvider",
          "iam:CreateOpenIDConnectProvider",
          "iam:TagOpenIDConnectProvider",
          "iam:UntagOpenIDConnectProvider",
          "iam:UpdateOpenIDConnectProviderThumbprint",
          "iam:RemoveClientIDFromOpenIDConnectProvider",
          "iam:DeleteOpenIDConnectProvider",
          "iam:AddClientIDToOpenIDConnectProvider",
          "cloudformation:*",
          "iam:Get*",
          "iam:List*",
          "iam:Create*",
          "iam:Update*",
          "iam:Tag*",
          "iam:Add*",
          "iam:Attach*"
        ],
        "Resource" : "*"
      },
      {
        "Sid" : "VisualEditor0",
        "Effect" : "Allow",
        "Action" : [
          "kafka:*",
          "kafka-cluster:*"
        ],
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "custom_policy_aws_managed_ec2" {
  role       = aws_iam_role.ec2_role_ssm.name
  policy_arn = aws_iam_policy.ngem-ops-eks-policy.arn
}
