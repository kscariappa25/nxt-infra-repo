locals {
  connector_config = jsondecode(file("${path.module}/connector_config.json"))
}

resource "aws_mskconnect_worker_configuration" "ngem_ops_msk_worker_config" {
  name                    = var.worker_configuration_name
  description             = "MSK Connect worker configuration example"
  properties_file_content = file(var.worker_properties_file)
  tags                    = var.tags
}

resource "aws_s3_bucket" "ngem_msk_custom_plugin" {
  bucket = "ngem-ops-msk-cluster-dev-custom-plugin"
  tags   = var.tags
}

resource "aws_s3_object" "ngem_msk_custom_plugin_object" {
  bucket = aws_s3_bucket.ngem_msk_custom_plugin.id
  key    = "debezium-connector-sqlserver-custom-plugin.zip"
  source = "debezium-connector-sqlserver-custom-plugin.zip"
  etag   = filemd5("debezium-connector-sqlserver-custom-plugin.zip")
}

resource "aws_mskconnect_custom_plugin" "ngem_msk_custom_plugin" {
  name         = "nextgen-msk-debezium-sqlserver-custom-plugin"
  content_type = "ZIP"

  location {
    s3 {
      bucket_arn = aws_s3_bucket.ngem_msk_custom_plugin.arn
      file_key   = aws_s3_object.ngem_msk_custom_plugin_object.key
    }
  }
  tags = var.tags
}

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

resource "aws_mskconnect_connector" "ngem-ops-msk-dev-msk-connector" {
  name                 = "ngem-ops-msk-dev-msk-connector"
  kafkaconnect_version = "3.7.x"

  capacity {
    autoscaling {
      mcu_count        = 1
      min_worker_count = 1
      max_worker_count = 2
      scale_in_policy {
        cpu_utilization_percentage = 20
      }
      scale_out_policy {
        cpu_utilization_percentage = 80
      }
    }
  }

  connector_configuration = local.connector_config

  kafka_cluster {
    apache_kafka_cluster {
      bootstrap_servers = var.msk_cluster_bootstrap_servers
      vpc {
        subnets         = var.subnet_ids
        security_groups = var.security_group_ids
      }
    }
  }

  kafka_cluster_client_authentication {
    authentication_type = "IAM"
  }

  kafka_cluster_encryption_in_transit {
    encryption_type = "TLS"
  }

  plugin {
    custom_plugin {
      arn      = aws_mskconnect_custom_plugin.ngem_msk_custom_plugin.arn
      revision = aws_mskconnect_custom_plugin.ngem_msk_custom_plugin.latest_revision
    }
  }

  service_execution_role_arn = aws_iam_role.msk_connect_exec_role.arn

  worker_configuration {
    arn      = aws_mskconnect_worker_configuration.ngem_ops_msk_worker_config.arn
    revision = aws_mskconnect_worker_configuration.ngem_ops_msk_worker_config.latest_revision
  }
}
