variable "tags" {
  type = map(string)
}

resource "aws_kms_key" "ngem_ops_msk_kms_key" {
  description         = "Key for AWS MSK"
  enable_key_rotation = true
}

resource "aws_cloudwatch_log_group" "ngem_ops_msk_log_group" {
  name              = "kafka_broker_logs"
  retention_in_days = "90"
  kms_key_id        = aws_kms_key.ngem_ops_msk_kms_key.arn
}

resource "aws_msk_configuration" "ngem_ops_msk_config" {
  kafka_versions    = ["${var.msk_cluster_kafka_version}"]
  name              = "${var.msk_cluster_name}-config"
  server_properties = <<EOF
auto.create.topics.enable = true
delete.topic.enable = true
EOF
}

resource "aws_msk_cluster" "ngem_ops_msk_cluster" {
  cluster_name           = var.msk_cluster_name
  kafka_version          = "${var.msk_cluster_kafka_version}"
  number_of_broker_nodes = var.number_of_broker_nodes

  broker_node_group_info {
    instance_type = "${var.msk_cluster_instance_type}"
    storage_info {
      ebs_storage_info {
        volume_size = "${var.msk_cluster_ebs_storage_volume_size}"
      }
    }
    client_subnets  = var.msk_private_subnet_ids
    security_groups = [aws_security_group.msk_cluster_security_group.id]
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
    }
    encryption_at_rest_kms_key_arn = aws_kms_key.ngem_ops_msk_kms_key.arn
  }

  client_authentication {
    sasl {
      iam = true
    }
  }

  configuration_info {
    arn      = aws_msk_configuration.ngem_ops_msk_config.arn
    revision = aws_msk_configuration.ngem_ops_msk_config.latest_revision
  }

  open_monitoring {
    prometheus {
      jmx_exporter {
        enabled_in_broker = true
      }
      node_exporter {
        enabled_in_broker = true
      }
    }
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.ngem_ops_msk_log_group.name
      }
    }
  }

  tags = var.tags
}

resource "aws_security_group" "msk_cluster_security_group" {
  name   = "${var.msk_cluster_name}"
  vpc_id = var.msk_vpc_id

  ingress {
    from_port   = 0
    to_port     = 9098
    protocol    = "TCP"
    cidr_blocks = var.msk_private_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
