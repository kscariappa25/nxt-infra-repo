resource "aws_iam_role" "msk_connect_exec_role" {
  name = "${var.worker_configuration_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        "Effect" : "Allow",
        "Principal" : { "Service" : "kafkaconnect.amazonaws.com" },
        "Action" : "sts:AssumeRole",
        "Condition" : {
          "StringEquals" : { "aws:SourceAccount" : "${var.aws_account_id}" },
          "ArnLike" : {
            "aws:SourceArn" : "arn:aws:kafkaconnect:${var.aws_region}:${var.aws_account_id}:connector/*/*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "msk_connect_exec_role_custom" {
  name = "${var.worker_configuration_name}-policy"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Action" : ["kafka:DescribeCluster", "kafka:DescribeClusterV2", "kafka:GetBootstrapBrokers"],
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "MSKClusterAccess"
      },
      {
        "Action" : [
          "kafka-cluster:Connect", "kafka-cluster:DescribeCluster",
          "kafka-cluster:ReadData", "kafka-cluster:DescribeTopic",
          "kafka-cluster:WriteData", "kafka-cluster:CreateTopic",
          "kafka-cluster:AlterGroup", "kafka-cluster:DescribeGroup"
        ],
        "Effect" : "Allow",
        "Resource" : "*"
      },
      {
        "Action" : ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath", "ssm:GetParameterHistory"],
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "Statement1"
      },
      {
        "Action" : ["s3:GetObject", "s3:ListBucket", "s3:PutObject"],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:s3:::*", "arn:aws:s3:::/"],
        "Sid" : "S3PluginAccess"
      },
      {
        "Action" : [
          "logs:CreateLogGroup", "logs:CreateLogStream",
          "logs:PutLogEvents", "logs:DescribeLogStreams", "logs:DescribeLogGroups"
        ],
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "MSKLogGroupAccess"
      },
      {
        "Action" : [
          "secretsmanager:GetResourcePolicy", "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret", "secretsmanager:ListSecretVersionIds"
        ],
        "Effect" : "Allow",
        "Resource" : ["arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:*"]
      }
    ]
    }
  )
}

resource "aws_iam_role_policy_attachment" "connect_policy_attachment" {
  role       = aws_iam_role.msk_connect_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonMSKFullAccess"
}

resource "aws_iam_role_policy_attachment" "connect_policy_attachment_custom" {
  role       = aws_iam_role.msk_connect_exec_role.name
  policy_arn = aws_iam_policy.msk_connect_exec_role_custom.arn
}
