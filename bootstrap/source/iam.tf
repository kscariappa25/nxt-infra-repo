variable "source_iam_role_name" {
  type        = string
  description = "Provide the cross account source name"
}

variable "destination_accountid" {
  type        = number
  description = "Provide the cross account Destination name"
}

variable "destination_role_name" {
  type        = string
  description = "Provide the cross account Destination name"
}

variable "cross_account_role_iam_policies" {
  type        = list(string)
  description = "Provide the list of required IAM policy List"
  default = [
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
    "arn:aws:iam::aws:policy/AmazonRDSDataFullAccess",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
    "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy",
    "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy",
    "arn:aws:iam::aws:policy/AmazonEKSComputePolicy",
    "arn:aws:iam::aws:policy/AdministratorAccess"
  ]
}

resource "aws_iam_role" "codebuild_role" {
  name = "${var.source_iam_role_name}-role"
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Action" : "sts:AssumeRole",
        "Principal" : {
          "Service" : ["codebuild.amazonaws.com", "codepipeline.amazonaws.com"]
        },
        "Effect" : "Allow"
      }
    ]
  })
}

resource "aws_iam_policy" "assume_role_policy" {
  name        = "${var.source_iam_role_name}-policy"
  description = "Assume Role permission for Destination Account"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Resource": "arn:aws:iam::${var.destination_accountid}:role/${var.destination_role_name}-role",
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "attach_permissions" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.assume_role_policy.arn
}

resource "aws_iam_role_policy_attachment" "attach_policy_aws_managed" {
  role       = aws_iam_role.codebuild_role.name
  for_each   = toset(var.cross_account_role_iam_policies)
  policy_arn = each.key
}
